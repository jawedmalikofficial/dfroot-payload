#!/system/bin/sh
# TMT rootd — exec'd as uid=0 by dfroot.ko UMH (bootstrap path patched to /data/local/tmp/df/b)
# Full Android env for children (UMH env is bare):
export ANDROID_DATA=/data ANDROID_ROOT=/system ANDROID_STORAGE=/storage HOME=/data/local/tmp
export PATH=/product/bin:/apex/com.android.runtime/bin:/apex/com.android.art/bin:/system_ext/bin:/system/bin:/odm/bin:/vendor/bin:/vendor/xbin

log -t dfroot "TMT rootd: starting uid=$(id -u) selinux=$(getenforce)"
touch /dev/dfm5
touch /dev/dfm6
mkdir -p /data/local/tmp/df
chmod 777 /data/local/tmp/df
echo ok > /data/local/tmp/df/ready
chmod 666 /data/local/tmp/df/ready

# --- standard `su` interface (TMT-style tools): overlay /system_ext/bin ---
if [ -f /data/local/tmp/df/su ] && [ ! -e /system_ext/bin/su ]; then
  mkdir -p /data/local/tmp/df/sebin
  cp -a /system_ext/bin/. /data/local/tmp/df/sebin/ 2>/dev/null
  cp /data/local/tmp/df/su /data/local/tmp/df/sebin/su
  chmod 0755 /data/local/tmp/df/sebin/su
  mount --bind /data/local/tmp/df/sebin /system_ext/bin \
    && log -t dfroot "TMT rootd: su shim live @ /system_ext/bin/su" \
    || log -t dfroot "TMT rootd: sebin bind-mount FAILED"
fi

log -t dfroot "TMT rootd: listening 127.0.0.1:57570"
exec nc -s 127.0.0.1 -p 57570 -E -L /system/bin/sh
