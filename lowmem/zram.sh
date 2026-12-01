#!/system/bin/sh
# zram swap for a 1 GB device. The stock enableswap.sh wrote disksize 0, i.e. no swap at all.
SIZE=402653184   # 384 MB of zram; with lzo expect roughly 2-3x compression
echo lzo > /sys/block/zram0/comp_algorithm 2>/dev/null
echo 4 > /sys/block/zram0/max_comp_streams 2>/dev/null
echo $SIZE > /sys/block/zram0/disksize
/system/bin/tiny_mkswap /dev/block/zram0
/system/bin/tiny_swapon /dev/block/zram0
echo 80 > /proc/sys/vm/swappiness
