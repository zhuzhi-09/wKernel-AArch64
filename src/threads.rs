//! Waiting for a futex.

use std::sync::{Condvar, Mutex};
use std::time::Instant;

/// One thread parked in `futex(FUTEX_WAIT*)`.
pub struct FutexWaiter {
    pub bitset: u32,
    woken: Mutex<bool>,
    cv: Condvar,
}

impl FutexWaiter {
    pub fn new(bitset: u32) -> Self {
        FutexWaiter { bitset, woken: Mutex::new(false), cv: Condvar::new() }
    }

    pub fn wake(&self) {
        *self.woken.lock().unwrap_or_else(|p| p.into_inner()) = true;
        self.cv.notify_one();
    }

    /// Waits until woken or until `deadline`. Returns whether it was woken.
    pub fn wait(&self, deadline: Option<Instant>) -> bool {
        let mut w = self.woken.lock().unwrap_or_else(|p| p.into_inner());
        while !*w {
            match deadline {
                None => w = self.cv.wait(w).unwrap_or_else(|p| p.into_inner()),
                Some(d) => {
                    let now = Instant::now();
                    if now >= d {
                        return false;
                    }
                    w = self.cv.wait_timeout(w, d - now).unwrap_or_else(|p| p.into_inner()).0;
                }
            }
        }
        true
    }
}
