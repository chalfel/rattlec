use std::time::Duration;

fn main() {
    let worker = std::thread::spawn(|| warm::sum(&[20, 22]));
    std::thread::sleep(Duration::from_millis(1));
    let total = worker.join().unwrap_or(0);
    println!("rattlec works: {} {}", total, warm::random().len());
}
