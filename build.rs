//! Builds dynarmic and our C API over it (C++, via CMake). build.ps1 fetches the sources and says where they are:
//! WK_DYNARMIC: dynarmic with its submodules and our patches; WK_BOOST: a folder with boost/ in it (headers only).

fn main() {
    for p in ["dynarmic/shim.cpp", "dynarmic/CMakeLists.txt", "dynarmic/patches"] {
        println!("cargo:rerun-if-changed={p}");
    }
    let var = |name: &str| {
        println!("cargo:rerun-if-env-changed={name}");
        std::env::var(name).unwrap_or_else(|_| panic!("{name} is not set; build with build.ps1")).replace('\\', "/")
    };
    let dst = cmake::Config::new("dynarmic")
        .generator("Ninja")
        .profile("Release")
        .define("DYNARMIC_SRC", var("WK_DYNARMIC"))
        .define("BOOST_ROOT", var("WK_BOOST"))
        .build();
    println!("cargo:rustc-link-search=native={}", dst.join("lib").display());
    for lib in ["a2w_dynarmic", "dynarmic", "mcl", "fmt", "Zydis", "Zycore"] {
        println!("cargo:rustc-link-lib=static={lib}");
    }
}
