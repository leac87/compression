//! Minimal bindings to Windows CNG. Requires Windows 10 or newer.
use std::ffi::c_void;
use std::io::{Error, Result};
use std::ptr::null_mut;
type Handle = *mut c_void;
#[link(name = "bcrypt")]
unsafe extern "system" {
    fn BCryptOpenAlgorithmProvider(
        out: *mut Handle,
        id: *const u16,
        provider: *const u16,
        flags: u32,
    ) -> i32;
    fn BCryptHash(
        h: Handle,
        key: *const u8,
        ks: u32,
        data: *const u8,
        n: u32,
        out: *mut u8,
        size: u32,
    ) -> i32;
    fn BCryptCloseAlgorithmProvider(h: Handle, flags: u32) -> i32;
    fn BCryptGenRandom(h: Handle, out: *mut u8, len: u32, flags: u32) -> i32;
}
fn check(status: i32) -> Result<()> {
    if status < 0 {
        Err(Error::other(format!("Windows CNG status {status:#x}")))
    } else {
        Ok(())
    }
}
pub fn sha(input: &[u8]) -> Result<[u8; 32]> {
    let n = u32::try_from(input.len()).map_err(Error::other)?;
    let mut out = [0u8; 32];
    let mut h = null_mut();
    let alg: Vec<u16> = "SHA256\0".encode_utf16().collect();
    // SAFETY: the algorithm name is NUL-terminated, both buffers have the
    // lengths supplied and the handle is closed on either result of BCryptHash.
    unsafe {
        check(BCryptOpenAlgorithmProvider(
            &mut h,
            alg.as_ptr(),
            std::ptr::null(),
            0,
        ))?;
        let status = BCryptHash(
            h,
            std::ptr::null(),
            0,
            input.as_ptr(),
            n,
            out.as_mut_ptr(),
            32,
        );
        check(BCryptCloseAlgorithmProvider(h, 0))?;
        check(status)?;
    }
    Ok(out)
}
pub fn unique() -> Result<String> {
    let mut bytes = [0u8; 16];
    // SAFETY: 2 selects the system-preferred generator with a null handle.
    unsafe {
        check(BCryptGenRandom(null_mut(), bytes.as_mut_ptr(), 16, 2))?;
    }
    Ok(format!("rpja-{:032x}", u128::from_le_bytes(bytes)))
}
