fn main() {
    println!("cargo::rerun-if-changed=cpp");
    println!("cargo::rerun-if-changed=include");
    cc::Build::new()
        .cpp(true)
        .std("c++20")
        .include("include")
        .include("sdk/vise-bridge/sdk/include")
        .include("sdk/pengvin-mod/include")
        .flag("-fno-gnu-unique")
        .flag("-fvisibility=hidden")
        .flag("-Wno-missing-field-initializers")
        .file("cpp/slots.cpp")
        .compile("perpetuity_slots");
    println!("cargo::rustc-cdylib-link-arg=-Wl,-z,defs");
}
