load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")
load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("//soc-repo:target_variants.bzl", "get_all_variants")

def _define_modules_for_target_variant(target, variant):
    tv = "{}_{}".format(target, variant)

    kernel_build = "//soc-repo:{}_base_kernel".format(tv)

    ddk_module(
        name = "{}_btpower".format(tv),
        srcs = native.glob([
            "pwr/btpower.c",
            "include/*.h",
        ]),
        includes = ["include"],
        kconfig = "pwr/Kconfig",
        out = "btpower.ko",
        kernel_build = kernel_build,
        deps = [
            "//soc-repo:all_headers",
            "//wlan/platform:{}_cnss_utils".format(tv),
            "//wlan/platform:wlan-platform-headers",
            ":bt-platform-headers",
        ],
    )

    ddk_module(
        name = "{}_bt_fm_slim".format(tv),
        srcs = native.glob([
            "slimbus/btfm_slim.c",
            "slimbus/btfm_slim_slave.c",
            "slimbus/btfm_slim_codec.c",
            "slimbus/*.h",
            "include/*.h",
        ]),
        includes = ["include"],
        kconfig = "slimbus/Kconfig",
        out = "bt_fm_slim.ko",
        kernel_build = kernel_build,
        deps = [
            "//soc-repo:all_headers",
            "//soc-repo:{}/drivers/slimbus/slimbus".format(tv),
            ":{}_btpower".format(tv),
            ":bt-platform-headers",
        ],
    )

    pkg_files(
        name = "{}_dist_files".format(tv),
        srcs = [
            ":{}_btpower".format(tv),
            ":{}_bt_fm_slim".format(tv),
        ],
        visibility = ["//visibility:private"],
        strip_prefix = strip_prefix.files_only(),
    )

    pkg_install(
        name = "{}_bt-kernel_dist".format(tv),
        srcs = [":{}_dist_files".format(tv)],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )

def define_modules():
    for (t, v) in get_all_variants():
        if t == "kalama-le":
            _define_modules_for_target_variant(t, v)
