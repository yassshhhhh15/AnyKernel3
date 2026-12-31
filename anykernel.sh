### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# begin properties
properties() { '
kernel.string=Linux 6.18 | ColorOS 17
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=RMX3371
device.name2=RE54E4L1
device.name3=spartan
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
'; } # end properties

### AnyKernel install
# begin attributes
attributes() {
set_perm_recursive 0 0 755 644 $ramdisk/*;
set_perm_recursive 0 0 750 750 $ramdisk/init* $ramdisk/sbin;
} # end attributes


## boot shell variables
block=/dev/block/bootdevice/by-name/boot;
is_slot_device=auto;
ramdisk_compression=auto;
patch_vbmeta_flag=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh && attributes;

# boot install
dump_boot; # use split_boot to skip ramdisk unpack, e.g. for devices with init_boot ramdisk

# the kernel brings its own options, drop those of older kernels that win over them
for option in console= earlycon= video=vfb: msm_rtb.filter= log_buf_len= firmware_class.path=; do
  sed -i -e ":a" -e "/^cmdline=/s;\([= ]\)$option[^ ]* *;\1;" -e "ta" $split_img/header;
done;

vbmeta_disable_verification;

# Image has its device trees inside. Drop the copy that is cut from the old
# kernel, or every flash makes the boot image bigger until it does not fit.
rm -f $split_img/kernel_dtb;

write_boot;

