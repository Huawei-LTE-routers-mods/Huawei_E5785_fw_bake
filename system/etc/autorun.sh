#!/system/bin/busyboxx sh

mkdir bin
ln -s /system/bin/sh /bin/sh

busybox echo 0 > /proc/sys/net/netfilter/nf_conntrack_checksum

temp=$(cat /sys/class/power_supply/battery/temp)
if [ $temp -eq -30 ]; then
	echo -ne '\x00\x00\x82\xe5' | dd of=/dev/mem bs=1 seek=2797765824
fi

mkdir /dev/net && busyboxx mknod /dev/net/tun c 10 200
mkdir -p /data/userdata/ussd
chown 1000:1000 /data/userdata/ussd

# Clear AT datalock. Stock kernels are built without CONFIG_DEVKMEM, so the
# old /dev/kmem dd here was a silent no-op (it just created a regular file at
# /dev/kmem). The datalock kernel module does this portably; build it from
# https://github.com/depau/e5785-resources (datalock/) and install it as
# /system/etc/datalock_patch.ko.
[ -f /system/etc/datalock_patch.ko ] && /system/bin/insmod /system/etc/datalock_patch.ko

for FILE in /etc/autorun.d/*.sh; do
    /bin/sh "$FILE"
done

/etc/huawei_process_start

mv /sbin/adbd /sbin/adbd~

#busyboxx telnetd -l /bin/sh
#adbd &

mkdir -p /data/dropbear
dropbear -R

/app/prometheus/start_exporter.sh
