//! Minimal ETL CPU-sample profiler: reads a WPR trace with the Windows ETW
//! consumer API, keeps the SampledProfile events (and their stacks) of
//! processes running a given exe, and prints hot functions resolved with
//! dbghelp.  Usage: etlprof <trace.etl> <exe-name> <exe-path> [top]
use std::collections::{HashMap, HashSet};

use windows_sys::core::GUID;
use windows_sys::Win32::System::Diagnostics::Debug::*;
use windows_sys::Win32::System::Diagnostics::Etw::*;

const PERFINFO: GUID = GUID::from_u128(0xce1dbfb4_137e_4da6_87b0_3f59aa102cbc);
const STACKWALK: GUID = GUID::from_u128(0xdef2fe46_7bd6_4b80_bd94_f57fe20d0ce3);
const IMAGE: GUID = GUID::from_u128(0x2cb15d1d_5fc1_11d2_abe1_00a0c911f518);
const THREAD: GUID = GUID::from_u128(0x3d6fa8d1_fe05_11d0_9dda_00c04fd7ba7c);

struct Sample {
    ts: i64,
    pid: u32,
    name: String,
    tid: u32,
    ip: u64,
    frames: Vec<u64>,
    keys: Vec<u64>,
}

#[derive(Default)]
struct State {
    exe: String,
    tid_pid: HashMap<u32, u32>,
    thread_name: HashMap<u32, String>,
    images: HashMap<u32, Vec<(u64, u64, String)>>,
    exe_pids: HashSet<u32>,
    samples: Vec<Sample>,
    pending: HashMap<(u32, u64), usize>,
    all_samples: u64,
    pid_samples: HashMap<u32, u64>,
    first_ts: i64,
    last_ts: i64,
    events: u64,
    thread_ops: HashMap<u8, u64>,
    stack_ops: HashMap<u8, u64>,
    cs_out: HashMap<(u32, i8), u64>,
    cs_in: HashMap<u32, u64>,
    ypending: HashMap<(u32, u64), usize>,
    ystacks: Vec<(u32, Vec<u64>)>,
    stack_defs: HashMap<u64, Vec<u64>>,
}

static mut STATE: *mut State = std::ptr::null_mut();

fn rd_u32(d: &[u8], o: usize) -> u32 {
    d.get(o..o + 4).map(|b| u32::from_le_bytes(b.try_into().unwrap())).unwrap_or(0)
}
fn rd_u64(d: &[u8], o: usize) -> u64 {
    d.get(o..o + 8).map(|b| u64::from_le_bytes(b.try_into().unwrap())).unwrap_or(0)
}
fn rd_wstr(d: &[u8], o: usize) -> String {
    let mut v = Vec::new();
    let mut i = o;
    while i + 1 < d.len() {
        let c = u16::from_le_bytes([d[i], d[i + 1]]);
        if c == 0 {
            break;
        }
        v.push(c);
        i += 2;
    }
    String::from_utf16_lossy(&v)
}

unsafe extern "system" fn on_event(rec: *mut EVENT_RECORD) {
    let st = unsafe { &mut *STATE };
    let rec = unsafe { &*rec };
    st.events += 1;
    if st.events % 20_000_000 == 0 {
        eprintln!("  {} M events, {} samples kept", st.events / 1_000_000, st.samples.len());
    }
    let h = &rec.EventHeader;
    let d: &[u8] = if rec.UserData.is_null() {
        &[]
    } else {
        unsafe { std::slice::from_raw_parts(rec.UserData as *const u8, rec.UserDataLength as usize) }
    };
    let op = h.EventDescriptor.Opcode;
    let p = h.ProviderId;
    let eq = |g: &GUID| g.data1 == p.data1 && g.data2 == p.data2 && g.data3 == p.data3 && g.data4 == p.data4;
    if eq(&PERFINFO) && op == 46 {
        let ip = rd_u64(d, 0);
        let tid = rd_u32(d, 8);
        st.all_samples += 1;
        if st.first_ts == 0 {
            st.first_ts = h.TimeStamp;
        }
        st.last_ts = h.TimeStamp;
        let pid = st.tid_pid.get(&tid).copied().unwrap_or(u32::MAX);
        *st.pid_samples.entry(pid).or_default() += 1;
        if st.exe_pids.contains(&pid) {
            st.pending.insert((tid, h.TimeStamp as u64), st.samples.len());
            let name = st.thread_name.get(&tid).cloned().unwrap_or_default();
            st.samples.push(Sample { ts: h.TimeStamp, pid, name, tid, ip, frames: Vec::new(), keys: Vec::new() });
        }
    } else if eq(&STACKWALK) && op != 32 {
        *st.stack_ops.entry(op).or_default() += 1;
        match op {
            // Key definitions (create, rundown): key, then frames.
            34 | 36 => {
                let key = rd_u64(d, 0);
                let n = d.len().saturating_sub(8) / 8;
                st.stack_defs.insert(key, (0..n).map(|k| rd_u64(d, 8 + k * 8)).collect());
            }
            // Kernel / user stack given by key.
            37 | 38 => {
                let ts = rd_u64(d, 0);
                let tid = rd_u32(d, 12);
                let key = rd_u64(d, 16);
                if let Some(&i) = st.pending.get(&(tid, ts)) {
                    if let Some(f) = st.stack_defs.get(&key) {
                        let f = f.clone();
                        st.samples[i].frames.extend(f);
                    } else {
                        st.samples[i].keys.push(key);
                    }
                }
            }
            _ => {}
        }
    } else if eq(&STACKWALK) && op == 32 {
        *st.stack_ops.entry(op).or_default() += 1;
        let ts = rd_u64(d, 0);
        let tid = rd_u32(d, 12);
        if let Some(&i) = st.ypending.get(&(tid, ts)) {
            let n = (d.len() - 16) / 8;
            let f = &mut st.ystacks[i].1;
            for k in 0..n {
                f.push(rd_u64(d, 16 + k * 8));
            }
        }
        if let Some(&i) = st.pending.get(&(tid, ts)) {
            let n = (d.len() - 16) / 8;
            let s = &mut st.samples[i];
            for k in 0..n {
                s.frames.push(rd_u64(d, 16 + k * 8));
            }
        }
    } else if eq(&THREAD) {
        *st.thread_ops.entry(op).or_default() += 1;
        if op == 36 && d.len() >= 16 {
            let new_tid = rd_u32(d, 0);
            let old_tid = rd_u32(d, 4);
            let reason = d[12] as i8;
            let pids = &st.exe_pids;
            if st.tid_pid.get(&old_tid).is_some_and(|p| pids.contains(p)) {
                *st.cs_out.entry((old_tid, reason)).or_default() += 1;
                if reason == 33 && st.ystacks.len() < 2_000_000 {
                    st.ypending.insert((old_tid, h.TimeStamp as u64), st.ystacks.len());
                    st.ypending.insert((new_tid, h.TimeStamp as u64), st.ystacks.len());
                    st.ystacks.push((old_tid, Vec::new()));
                }
            }
            if st.tid_pid.get(&new_tid).is_some_and(|p| pids.contains(p)) {
                *st.cs_in.entry(new_tid).or_default() += 1;
            }
        }
        match op {
            1 | 3 => {
                let pid = rd_u32(d, 0);
                let tid = rd_u32(d, 4);
                st.tid_pid.insert(tid, pid);
            }
            72 | 66 => {
                let pid = rd_u32(d, 0);
                let tid = rd_u32(d, 4);
                let name = rd_wstr(d, 8);
                st.tid_pid.entry(tid).or_insert(pid);
                if !name.is_empty() {
                    st.thread_name.insert(tid, name);
                }
            }
            _ => {}
        }
    } else if eq(&IMAGE) && matches!(op, 10 | 3) {
        let base = rd_u64(d, 0);
        let size = rd_u64(d, 8);
        let pid = rd_u32(d, 16);
        let name = rd_wstr(d, 56);
        if name.to_ascii_lowercase().ends_with(&st.exe) {
            st.exe_pids.insert(pid);
        }
        st.images.entry(pid).or_default().push((base, size, name));
    }
}

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(Some(0)).collect()
}

struct Syms {
    h: windows_sys::Win32::Foundation::HANDLE,
    exe_base: u64,
    exe_end: u64,
    mods: Vec<(u64, u64, String)>,
    kmods: Vec<(u64, u64, String)>,
    nt: (u64, u64),
    cache: HashMap<u64, (String, String)>,
}

impl Syms {
    fn module(&self, a: u64) -> String {
        if a >= 0xFFFF_8000_0000_0000 {
            for (b, s, n) in &self.kmods {
                if a >= *b && a < b + s {
                    return format!("k:{}", n.rsplit(['\\', '/']).next().unwrap_or(n));
                }
            }
            return "[kernel]".into();
        }
        for (b, s, n) in &self.mods {
            if a >= *b && a < b + s {
                return n.rsplit(['\\', '/']).next().unwrap_or(n).to_string();
            }
        }
        "[unknown/jit]".into()
    }
    /// (function, file:line)
    fn resolve(&mut self, a: u64) -> (String, String) {
        if let Some(v) = self.cache.get(&a) {
            return v.clone();
        }
        if self.nt.0 != 0 && a >= self.nt.0 && a < self.nt.1 {
            let mut buf = vec![0u64; (std::mem::size_of::<SYMBOL_INFOW>() + 1024 * 2) / 8 + 1];
            let si = buf.as_mut_ptr() as *mut SYMBOL_INFOW;
            unsafe {
                (*si).SizeOfStruct = std::mem::size_of::<SYMBOL_INFOW>() as u32;
                (*si).MaxNameLen = 1000;
            }
            let mut disp = 0u64;
            let f = if unsafe { SymFromAddrW(self.h, a, &mut disp, si) } != 0 {
                let n = unsafe { (*si).NameLen as usize };
                format!("nt!{}", String::from_utf16_lossy(unsafe { std::slice::from_raw_parts((*si).Name.as_ptr(), n) }))
            } else {
                "k:ntoskrnl.exe".to_string()
            };
            let v = (f, String::new());
            self.cache.insert(a, v.clone());
            return v;
        }
        let v = if a >= self.exe_base && a < self.exe_end {
            let mut buf = vec![0u64; (std::mem::size_of::<SYMBOL_INFOW>() + 2048 * 2) / 8 + 1];
            let si = buf.as_mut_ptr() as *mut SYMBOL_INFOW;
            unsafe {
                (*si).SizeOfStruct = std::mem::size_of::<SYMBOL_INFOW>() as u32;
                (*si).MaxNameLen = 2000;
            }
            let mut disp = 0u64;
            let f = if unsafe { SymFromAddrW(self.h, a, &mut disp, si) } != 0 {
                let n = unsafe { (*si).NameLen as usize };
                let p = unsafe { std::slice::from_raw_parts((*si).Name.as_ptr(), n) };
                String::from_utf16_lossy(p)
            } else {
                format!("victory.exe+{:#x}", a - self.exe_base)
            };
            let mut line: IMAGEHLP_LINEW64 = unsafe { std::mem::zeroed() };
            line.SizeOfStruct = std::mem::size_of::<IMAGEHLP_LINEW64>() as u32;
            let mut d32 = 0u32;
            let l = if unsafe { SymGetLineFromAddrW64(self.h, a, &mut d32, &mut line) } != 0 {
                let mut n = 0;
                while unsafe { *line.FileName.add(n) } != 0 {
                    n += 1;
                }
                let fname = String::from_utf16_lossy(unsafe { std::slice::from_raw_parts(line.FileName, n) });
                let short = match fname.find("crates") {
                    Some(i) => fname[i..].to_string(),
                    None => fname.rsplit(['\\', '/']).take(2).collect::<Vec<_>>().into_iter().rev().collect::<Vec<_>>().join("/"),
                };
                format!("{}:{}", short, line.LineNumber)
            } else {
                String::new()
            };
            (f, l)
        } else {
            (self.module(a), String::new())
        };
        self.cache.insert(a, v.clone());
        v
    }
}

fn group(name: &str) -> String {
    let t: String = name.trim_end_matches(|c: char| c.is_ascii_digit() || c == '-' || c == '_' || c == ' ').to_string();
    if t.is_empty() { name.to_string() } else { t }
}

fn top(map: HashMap<String, u64>, total: u64, n: usize, title: &str) {
    let mut v: Vec<_> = map.into_iter().collect();
    v.sort_by(|a, b| b.1.cmp(&a.1));
    println!("\n=== {title} ===");
    for (k, c) in v.into_iter().take(n) {
        println!("{:6.2}%  {:8}  {}", c as f64 * 100.0 / total.max(1) as f64, c, k);
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let etl = &args[1];
    let exe = args[2].to_ascii_lowercase();
    let exe_path = &args[3];
    let n: usize = args.get(4).and_then(|s| s.parse().ok()).unwrap_or(60);
    let mut state = Box::new(State { exe, ..Default::default() });
    unsafe { STATE = &mut *state };

    let mut name = wide(etl);
    let mut lf: EVENT_TRACE_LOGFILEW = unsafe { std::mem::zeroed() };
    lf.LogFileName = name.as_mut_ptr();
    lf.Anonymous1.ProcessTraceMode = PROCESS_TRACE_MODE_EVENT_RECORD | PROCESS_TRACE_MODE_RAW_TIMESTAMP;
    lf.Anonymous2.EventRecordCallback = Some(on_event);
    let h = unsafe { OpenTraceW(&mut lf) };
    if h.Value == u64::MAX {
        eprintln!("OpenTrace failed: {}", std::io::Error::last_os_error());
        std::process::exit(1);
    }
    let freq = unsafe { lf.LogfileHeader.PerfFreq };
    eprintln!("processing {etl} ...");
    let r = unsafe { ProcessTrace(&h, 1, std::ptr::null(), std::ptr::null()) };
    unsafe { CloseTrace(h) };
    eprintln!("ProcessTrace -> {r}, {} events", state.events);

    let st = &mut *state;
    let defs = std::mem::take(&mut st.stack_defs);
    let mut late = 0u64;
    for smp in st.samples.iter_mut() {
        for k in std::mem::take(&mut smp.keys) {
            if let Some(f) = defs.get(&k) {
                smp.frames.extend(f.iter().copied());
                late += 1;
            }
        }
    }
    println!("stackwalk opcodes: {:?}; keys resolved after the fact: {late}", st.stack_ops);
    let secs = if freq > 0 { (st.last_ts - st.first_ts) as f64 / freq as f64 } else { 0.0 };
    println!("trace: {:.1} s of samples, {} samples in all, {} events", secs, st.all_samples, st.events);
    let mut pids: Vec<_> = st.exe_pids.iter().map(|p| (*p, st.pid_samples.get(p).copied().unwrap_or(0))).collect();
    pids.sort_by(|a, b| b.1.cmp(&a.1));
    println!("{} pids: {:?}", st.exe, pids);
    println!("thread opcodes: {:?}; names known: {}", st.thread_ops, st.thread_name.len());
    let mut busiest: Vec<_> = st.pid_samples.iter().collect();
    busiest.sort_by(|a, b| b.1.cmp(a.1));
    println!("busiest pids (samples): {:?}", &busiest[..busiest.len().min(8)]);
    let Some(&(pid, _)) = pids.first() else { return };

    // Symbols for the main exe of that pid.
    let mods = st.images.get(&pid).cloned().unwrap_or_default();
    let (eb, es) = mods.iter().find(|m| m.2.to_ascii_lowercase().ends_with(&st.exe)).map(|m| (m.0, m.1)).unwrap_or((0, 0));
    let fake = 0x5151usize as windows_sys::Win32::Foundation::HANDLE;
    unsafe {
        SymSetOptions(SYMOPT_UNDNAME | SYMOPT_DEFERRED_LOADS | SYMOPT_LOAD_LINES);
        let dir = std::path::Path::new(exe_path).parent().unwrap().to_string_lossy().to_string();
        let sp = wide(&dir);
        if SymInitializeW(fake, sp.as_ptr(), 0) == 0 {
            eprintln!("SymInitialize failed");
        }
        let ep = wide(exe_path);
        if SymLoadModuleExW(fake, std::ptr::null_mut(), ep.as_ptr(), std::ptr::null(), eb, es as u32, std::ptr::null(), 0) == 0 {
            eprintln!("SymLoadModuleEx failed: {}", std::io::Error::last_os_error());
        }
    }
    let kmods: Vec<(u64, u64, String)> = [0u32, 4, u32::MAX].iter().flat_map(|p| st.images.get(p).cloned().unwrap_or_default()).filter(|m| m.0 >= 0xFFFF_8000_0000_0000).collect();
    eprintln!("kernel modules known: {}", kmods.len());
    let nt = kmods.iter().find(|m| m.2.to_ascii_lowercase().ends_with("ntoskrnl.exe")).map(|m| (m.0, m.0 + m.1)).unwrap_or((0, 0));
    if nt.0 != 0 {
        let p = wide(r"C:\Windows\System32\ntoskrnl.exe");
        let r = unsafe { SymLoadModuleExW(fake, std::ptr::null_mut(), p.as_ptr(), std::ptr::null(), nt.0, (nt.1 - nt.0) as u32, std::ptr::null(), 0) };
        eprintln!("ntoskrnl symbols (exports) loaded: {}", r != 0);
    }
    let mut syms = Syms { h: fake, exe_base: eb, exe_end: eb + es, mods, kmods, nt, cache: HashMap::new() };

    let samples: Vec<&Sample> = st.samples.iter().filter(|s| s.pid == pid).collect();
    let total = samples.len() as u64;
    let with_stacks = samples.iter().filter(|s| !s.frames.is_empty()).count();
    println!("pid {pid}: {total} samples ({:.2} cores busy), {with_stacks} with stacks", total as f64 / secs.max(1e-9) / 1000.0);
    let tname = |tid: u32| st.thread_name.get(&tid).cloned().unwrap_or_else(|| format!("tid{tid}"));

    let mut by_thread: HashMap<String, u64> = HashMap::new();
    let mut by_group: HashMap<String, u64> = HashMap::new();
    let mut by_module: HashMap<String, u64> = HashMap::new();
    let mut excl: HashMap<String, u64> = HashMap::new();
    let mut excl_line: HashMap<String, u64> = HashMap::new();
    let mut incl: HashMap<String, u64> = HashMap::new();
    let mut group_excl: HashMap<String, HashMap<String, u64>> = HashMap::new();
    let mut group_incl: HashMap<String, HashMap<String, u64>> = HashMap::new();
    let mut group_total: HashMap<String, u64> = HashMap::new();
    for s in &samples {
        let tn = if s.name.is_empty() { tname(s.tid) } else { s.name.clone() };
        let g = group(&tn);
        *by_thread.entry(format!("{tn} ({})", s.tid)).or_default() += 1;
        *by_group.entry(g.clone()).or_default() += 1;
        *group_total.entry(g.clone()).or_default() += 1;
        // Leaf: first user frame of victory if the IP is in the kernel and the stack has user frames? Keep the IP.
        let leaf = s.ip;
        *by_module.entry(syms.module(leaf)).or_default() += 1;
        let (f, l) = syms.resolve(leaf);
        *excl.entry(f.clone()).or_default() += 1;
        *group_excl.entry(g.clone()).or_default().entry(f.clone()).or_default() += 1;
        if !l.is_empty() {
            *excl_line.entry(format!("{l}  [{f}]")).or_default() += 1;
        }
        let mut seen = HashSet::new();
        for &a in s.frames.iter() {
            let (f, _) = syms.resolve(a);
            if seen.insert(f.clone()) {
                *incl.entry(f.clone()).or_default() += 1;
                *group_incl.entry(g.clone()).or_default().entry(f).or_default() += 1;
            }
        }
    }
    if let Some(path) = args.get(5) {
        let mut folded: HashMap<String, u64> = HashMap::new();
        for s in &samples {
            let mut names: Vec<String> = Vec::with_capacity(s.frames.len());
            for &a in s.frames.iter().rev() {
                let (f, _) = syms.resolve(a);
                if f == "ntdll.dll" || f == "kernel32.dll" || f.starts_with("std::") || f.starts_with("core::ops::function") || f.starts_with("core::panic") || f.contains("__rust_begin_short_backtrace") {
                    continue;
                }
                let f = f.replace(';', ":");
                if names.last() != Some(&f) {
                    names.push(f);
                }
            }
            if s.frames.is_empty() {
                names.push(syms.resolve(s.ip).0);
            }
            *folded.entry(names.join(";")).or_default() += 1;
        }
        use std::io::Write;
        let mut w = std::io::BufWriter::new(std::fs::File::create(path).unwrap());
        for (k, c) in folded {
            writeln!(w, "{k} {c}").unwrap();
        }
        eprintln!("folded stacks written");
    }
    {
        // Per-thread busy share per second, and each thread's root function.
        let f = if freq > 0 { freq as f64 } else { 1e7 };
        let t0 = st.first_ts;
        let mut per: HashMap<u32, HashMap<i64, u64>> = HashMap::new();
        let mut proc_sec: HashMap<i64, u64> = HashMap::new();
        let mut root: HashMap<u32, HashMap<String, u64>> = HashMap::new();
        let skip = |n: &str| n == "ntdll.dll" || n == "kernel32.dll" || n == "[kernel]" || n.starts_with("std::") || n.starts_with("core::") || n.contains("__rust_begin_short_backtrace") || n.starts_with("alloc::");
        for s in &samples {
            let sec = ((s.ts - t0) as f64 / f) as i64;
            *per.entry(s.tid).or_default().entry(sec).or_default() += 1;
            *proc_sec.entry(sec).or_default() += 1;
            let r = s.frames.iter().rev().map(|&a| syms.resolve(a).0).find(|n| !skip(n)).unwrap_or_else(|| "?".into());
            *root.entry(s.tid).or_default().entry(r).or_default() += 1;
        }
        let mut secs: Vec<_> = proc_sec.iter().map(|(k, v)| (*k, *v)).collect();
        secs.sort();
        println!("\n=== process cores busy per second ===");
        let line: Vec<String> = secs.iter().map(|(k, v)| format!("{k}:{:.1}", *v as f64 / 1000.0)).collect();
        println!("{}", line.join(" "));
        // Busy seconds: process >= 6 cores.
        let busy: HashSet<i64> = secs.iter().filter(|(_, v)| *v >= 6000).map(|(k, _)| *k).collect();
        println!("seconds with >=6 cores busy: {}", busy.len());
        let mut rows: Vec<(u32, f64, f64, u64)> = per.iter().map(|(tid, m)| {
            let mut v: Vec<u64> = busy.iter().map(|s| m.get(s).copied().unwrap_or(0)).collect();
            v.sort();
            let mean = v.iter().sum::<u64>() as f64 / v.len().max(1) as f64 / 10.0;
            let p90 = v.get(v.len() * 9 / 10).copied().unwrap_or(0) as f64 / 10.0;
            (*tid, mean, p90, m.values().sum())
        }).collect();
        let mut kern: HashMap<u32, u64> = HashMap::new();
        for s in &samples { if s.ip >= 0xFFFF_8000_0000_0000 { *kern.entry(s.tid).or_default() += 1; } }
        rows.sort_by(|a, b| b.1.partial_cmp(&a.1).unwrap());
        println!("\n=== threads in busy seconds: mean% / p90% of one core, name, root ===");
        for (tid, mean, p90, _) in rows.iter().take(45) {
            let mut r: Vec<_> = root[tid].iter().collect();
            r.sort_by(|a, b| b.1.cmp(a.1));
            let tn = st.thread_name.get(tid).cloned().unwrap_or_default();
            let all = per[tid].values().sum::<u64>().max(1);
            println!("{:5.1}% {:5.1}% k{:3.0}%  tid{:<6} {:<20} {}", mean, p90, kern.get(tid).copied().unwrap_or(0) as f64 * 100.0 / all as f64, tid, tn, r[0].0.chars().take(110).collect::<String>());
        }
    }
    {
        let names = ["Executive","FreePage","PageIn","PoolAllocation","DelayExecution","Suspended","UserRequest","WrExecutive","WrFreePage","WrPageIn","WrPoolAllocation","WrDelayExecution","WrSuspended","WrUserRequest","WrEventPair","WrQueue","WrLpcReceive","WrLpcReply","WrVirtualMemory","WrPageOut","WrRendezvous","WrKeyedEvent","WrTerminated","WrProcessInSwap","WrCpuRateControl","WrCalloutStack","WrKernel","WrResource","WrPushLock","WrMutex","WrQuantumEnd","WrDispatchInt","WrPreempted","WrYieldExecution","WrFastMutex","WrGuardedMutex","WrRundown","WrAlertByThreadId","WrDeferredPreempt","WrPhysicalFault","WrIoRing","WrMdlCache"];
        let secs_f = secs.max(1e-9);
        let total_in: u64 = st.cs_in.values().sum();
        println!("\n=== context switches of the process: {:.0}/s switched in ===", total_in as f64 / secs_f);
        let mut by_reason: HashMap<i8, u64> = HashMap::new();
        let mut by_tid: HashMap<u32, (u64, HashMap<i8, u64>)> = HashMap::new();
        for (&(tid, r), &c) in &st.cs_out {
            *by_reason.entry(r).or_default() += c;
            let e = by_tid.entry(tid).or_default();
            e.0 += c;
            *e.1.entry(r).or_default() += c;
        }
        let rn = |r: i8| names.get(r as usize).copied().unwrap_or("?").to_string();
        let mut v: Vec<_> = by_reason.into_iter().collect();
        v.sort_by(|a, b| b.1.cmp(&a.1));
        for (r, c) in v.iter().take(10) { println!("  {:9.0}/s  {}", *c as f64 / secs_f, rn(*r)); }
        let mut t: Vec<_> = by_tid.into_iter().collect();
        t.sort_by(|a, b| b.1.0.cmp(&a.1.0));
        let mut roots: HashMap<u32, HashMap<String, u64>> = HashMap::new();
        for s in &samples {
            let r = s.frames.iter().rev().map(|&a| syms.resolve(a).0).find(|n| !(n == "ntdll.dll" || n == "kernel32.dll" || n.starts_with("std::") || n.starts_with("core::") || n.contains("__rust_begin") || n.starts_with("alloc::") || n.starts_with("nt!") || n.starts_with("k:"))).unwrap_or_else(|| "?".into());
            *roots.entry(s.tid).or_default().entry(r).or_default() += 1;
        }
        println!("  -- threads switching out most (per s), main reasons, root --");
        for (tid, (c, rs)) in t.iter().take(30) {
            let mut rv: Vec<_> = rs.iter().collect();
            rv.sort_by(|a, b| b.1.cmp(a.1));
            let reasons: Vec<String> = rv.iter().take(3).map(|(r, c)| format!("{}:{:.0}", rn(**r), **c as f64 / secs_f)).collect();
            let root = roots.get(tid).and_then(|m| m.iter().max_by_key(|e| e.1)).map(|e| e.0.clone()).unwrap_or_default();
            let name = st.thread_name.get(tid).cloned().unwrap_or_default();
            println!("  {:8.0}/s tid{:<6} {:<16} [{}] {}", *c as f64 / secs_f, tid, name, reasons.join(" "), root.chars().take(90).collect::<String>());
        }
    }
    {
        let ys = std::mem::take(&mut st.ystacks);
        let with: Vec<_> = ys.iter().filter(|(_, f)| !f.is_empty()).collect();
        println!("\n=== yields (WrYieldExecution) of the process: {} , {} with stacks; by first frames of ours ===", ys.len(), with.len());
        let mut by: HashMap<String, u64> = HashMap::new();
        for (_, f) in &with {
            let names: Vec<String> = f.iter().map(|&a| syms.resolve(a).0).filter(|n| !(n.starts_with("nt!") || n.starts_with("k:") || n == "[kernel]" || n == "ntdll.dll" || n == "KernelBase.dll" || n == "kernel32.dll" || n.starts_with("std::thread::yield") || n.starts_with("std::sys::"))).take(3).collect();
            *by.entry(names.join(" <- ")).or_default() += 1;
        }
        let mut v: Vec<_> = by.into_iter().collect();
        v.sort_by(|a, b| b.1.cmp(&a.1));
        for (k, c) in v.iter().take(25) { println!("  {:6.2}% {:8}  {}", *c as f64 * 100.0 / with.len().max(1) as f64, c, k.chars().take(240).collect::<String>()); }
    }
    top(by_group, total, 40, "samples by thread group (% of process)");
    top(by_thread, total, 40, "samples by thread");
    top(by_module, total, 25, "exclusive by module");
    top(excl, total, n, "exclusive by function");
    top(excl_line, total, n, "exclusive by source line");
    top(incl, total, n * 2, "inclusive by function (stacks)");
    let mut gs: Vec<_> = group_total.into_iter().collect();
    gs.sort_by(|a, b| b.1.cmp(&a.1));
    for (g, gt) in gs.into_iter().take(10) {
        top(group_excl.remove(&g).unwrap_or_default(), gt, 25, &format!("[{g}] exclusive ({gt} samples)"));
        top(group_incl.remove(&g).unwrap_or_default(), gt, 40, &format!("[{g}] inclusive ({gt} samples)"));
    }
}
