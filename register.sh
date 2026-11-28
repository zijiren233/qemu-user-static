#!/bin/sh

QEMU_BIN_DIR=${QEMU_BIN_DIR:-.}

if [ ! -d /proc/sys/fs/binfmt_misc ]; then
    echo "No binfmt support in the kernel."
    echo "  Try: '/sbin/modprobe binfmt_misc' from the host"
    exit 1
fi

if [ ! -f /proc/sys/fs/binfmt_misc/register ]; then
    mount binfmt_misc -t binfmt_misc /proc/sys/fs/binfmt_misc
fi

if [ "${1}" = "--reset" ]; then
    shift
    find /proc/sys/fs/binfmt_misc -type f -name 'qemu-*' -exec sh -c 'echo -1 > {}' \;
fi

./qemu-binfmt-conf.sh --qemu-path "${QEMU_BIN_DIR}" "$@"
status=$?

# Some kernels (e.g. Amazon Linux 2023) don't expose newly registered
# binfmt entries until the mountpoint is touched.
touch /proc/sys/fs/binfmt_misc 2>/dev/null || true

exit $status
