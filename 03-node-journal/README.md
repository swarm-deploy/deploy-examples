# Node Journal integration

This reference enables the **Events** tab on the Swarm Deploy **Cluster** page
for an existing [Node Journal](https://github.com/swarm-deploy/node-journal)
deployment.

Add the contents of [`swarm-deploy.yaml`](./swarm-deploy.yaml) to the Swarm
Deploy configuration. The endpoint must resolve from the Swarm Deploy service.
Attach Swarm Deploy and Node Journal to the same private overlay network and do
not publish the Node Journal gRPC port outside that network.

The integration is optional and read-only. Node Journal does not provide
authentication or TLS in this version, and Swarm Deploy does not send a separate
token. Omit `cluster.journal` when Node Journal is not installed.

After restarting Swarm Deploy, open **Cluster → Events** and check for a
recent event from a node that reports to this journal.

## Set volume scan intervals

For an existing [Node Agent Storage setup](https://github.com/swarm-deploy/node-agent#storage),
use Node Journal 0.3.0 or later with resource metrics enabled and an agent
build that supports configurable volume scans. Node Agent 0.3.0 ignores these
settings.

Copy either or both entries into the `environment` block of the `node-agent`
service and redeploy the agent.

```yaml
NODE_AGENT_STORAGE_ACTIVE_SCAN_INTERVAL: "5m"
NODE_AGENT_STORAGE_INACTIVE_SCAN_INTERVAL: "1h30m"
```

The defaults are `20m` for volumes used by running containers and `8h` for
volumes with only stopped containers or no attachments. Use positive durations.
Check successive size measurement times in **Cluster → Storage** on a controller
with Storage support. The inventory refreshes independently, and slow scans
can extend the interval.

## Store SQLite on a dedicated disk

Node Journal supports one `all`-mode replica with SQLite on a local persistent
disk. Do not place the database or its WAL files on NFS or another network
filesystem.

Choose the Swarm node that owns the disk and pin Node Journal to it:

```sh
docker node update --label-add node-journal.data=true <node-name>
```

On that node, identify the disk and its filesystem:

```sh
lsblk -f
sudo blkid /dev/<device>
```

If the disk is new and empty, create a filesystem first. **This erases the
selected device**, so verify the device name before running the command:

```sh
sudo mkfs.ext4 /dev/<device>
sudo blkid /dev/<device>
```

Create the mount point and add the disk to `/etc/fstab` by UUID so the path is
stable after reboot. Keep the mount required: if it is skipped, Docker can write
the database to the system disk through the underlying directory.

```fstab
UUID=<uuid> /mount/node-journal ext4 defaults 0 2
```

Then mount it and give the Node Journal container access. The image runs as
UID/GID `65532`:

```sh
sudo mkdir -p /mount/node-journal
sudo mount /mount/node-journal
sudo chown 65532:65532 /mount/node-journal
sudo chmod 0750 /mount/node-journal
findmnt /mount/node-journal
```

A bind mount hides the image-owned `/data` directory. Setting ownership on the
host path is therefore required; running the container as root or making the
directory world-writable is not necessary.

Use the mounted path in the Node Journal service and keep one replica on the
labeled node:

```yaml
services:
  node-journal:
    image: swarmdeployorg/node-journal:0.1.0
    volumes:
      - type: bind
        source: /mount/node-journal
        target: /data
    networks:
      - node-journal
    deploy:
      replicas: 1
      placement:
        constraints:
          - node.labels.node-journal.data == true

networks:
  node-journal:
    external: true
```

Node Journal stores the database at `/data/node-journal.sqlite`. Its
`database.max_size` limit applies to the main SQLite file, while WAL and SHM
files need additional free space. Use an immutable image digest in production
and use SQLite-aware backups, or stop Node Journal before copying the database
and its companion files.
