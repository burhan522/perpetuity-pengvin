fn main() {
    println!("cargo::rerun-if-changed=port");
    cc::Build::new()
        .cpp(true)
        .std("c++20")
        .include("port/include")
        .include("crates/vise-bridge/sdk/include")
        .include("crates/pengvin-mod/include")
        .flag("-fno-gnu-unique")
        .flag("-fvisibility=hidden")
        .flag("-Wno-missing-field-initializers")
        .file("port/cpp/slots.cpp")
        .compile("perpetuity_slots");
    println!("cargo::rustc-cdylib-link-arg=-Wl,-z,defs");
}
