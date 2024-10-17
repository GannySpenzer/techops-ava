#cloud-boothook
#!/bin/bash
# shellcheck disable=SC2154,SC2034,SC2128,SC2155,SC2206,SC2207,SC2046,SC2068,SC2125,SC1083

# Early exit 0 when script has already run for this instance-id,
# continue if new instance boot.
cloud-init-per instance do-hosts /bin/false && exit 0

exec > >(tee /var/log/user-data-efs.log | logger -t user-data-efs -s 2>/dev/console) 2>&1
# --- configurations --------------------------

echo "Mounting EFS..."
GHR_EFS_MOUNT_POINT="/mnt/efs"
GHR_EFS_FS_DNS="${efs_fs_dns}"

sudo mkdir -p $GHR_EFS_MOUNT_POINT
sudo mount -t nfs4 -o nfsvers=4.1,rsize=1048576,wsize=1048576,hard,timeo=600,retrans=2,noresvport "$GHR_EFS_FS_DNS:/" "$GHR_EFS_MOUNT_POINT" 

