To Boot with nographic:
"runqemu qemuarm64 nographic snapshot slirp"


Inside image:
root@qemuarm64:~# df -h
Filesystem                Size      Used Available Use% Mounted on
/dev/root                20.1M     13.4M      5.1M  72% /
devtmpfs                111.7M         0    111.7M   0% /dev
tmpfs                   112.6M     72.0K    112.5M   0% /run
tmpfs                   112.6M     60.0K    112.6M   0% /var/volatile

Turn off:
poweroff