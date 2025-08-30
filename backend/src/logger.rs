use std::fs::File;
use std::io::Write;
use std::time::Duration;
use sysinfo::{
    Components, Disks, Networks, System,
};
use log::{info, warn, error};
use flexi_logger::{Logger, Duplicate, FileSpec, Criterion, Naming, Cleanup, DeferredNow, Record};

use simplelog::*;
use tokio::time;

pub async fn start_cpu_logger() {
    let format = |w: &mut dyn Write, now: &mut DeferredNow, record: &Record| {
        write!(
            w,
            "[{}] {:<5} [{}] {}",
            now.now().format("%Y-%m-%d %H:%M:%S"),
            record.level(),
            record.module_path().unwrap_or("<unnamed>"),
            &record.args()
        )
    };
    // Inizializza logger su file
    flexi_logger::Logger::try_with_env_or_str("info")
        .unwrap()
        .format(format)
        .log_to_file(
            flexi_logger::FileSpec::default()
                .directory("logs")          // logs/ directory
                .basename("cpu_log")        // file prefix
                .suffix("log"),             // file extension
        )
        .rotate(
            flexi_logger::Criterion::Size(10_000), // 10 MB per file
            flexi_logger::Naming::Timestamps,          // use timestamped names
            flexi_logger::Cleanup::KeepLogFiles(5),    // keep last 5
        ).start().unwrap();

    info!("Server started 🚀");

    let mut sys = System::new_all();

    loop {
        sys.refresh_all();

        /*
        let networks = Networks::new_with_refreshed_list();
        println!("=> networks:");
        for (interface_name, data) in &networks {
            println!(
                "{interface_name}: {} B (down) / {} B (up)",
                data.total_received(),
                data.total_transmitted(),
            );
        }
         */
        sys.refresh_cpu_usage(); // Refreshing CPU usage.

        let mut n = 0;
        for cpu in sys.cpus() {
            info!("CPU_{}) usage: {:.2}%",n, cpu.cpu_usage());
            n = n+1;
        }
        let avg = sys.cpus().iter().map(|c| c.cpu_usage()).sum::<f32>() / sys.cpus().len() as f32;
        info!("avg CPU usage {:.2}%", avg);

        tokio::time::sleep(Duration::from_secs(120)).await;
    }
}
