//! Enough of the standard library to have its proofs checked: collections,
//! threads, time and a system call.

use std::collections::VecDeque;
use std::os::linux;

pub fn sum(values: &[u64]) -> u64 {
    let mut queue = VecDeque::new();
    for value in values {
        queue.push_back(*value);
    }
    let mut total: u64 = 0;
    while let Some(value) = queue.pop_front() {
        total = total.wrapping_add(value);
    }
    total
}

pub fn random() -> [u8; 8] {
    let mut bytes = [0u8; 8];
    linux::getrandom(&mut bytes, 0);
    bytes
}

#[cfg(test)]
mod tests {
    #[test]
    fn sums() {
        assert!(super::sum(&[1, 2, 3]) == 6);
    }
}
