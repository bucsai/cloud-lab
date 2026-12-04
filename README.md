# cloud-lab

An OCI Always Free homelab in the cloud.

```mermaid
flowchart LR
    user([You / visitors]) --> cf[Cloudflare]
    subgraph vm[cloudlab-vm]
        cfd[cloudflared] --> ssh[SSH]
        cfd --> apps[Docker apps]
    end
    cfd -- outbound tunnel --> cf
```

## Setup

1. Install OpenTofu and `cloudflared`. Put your SSH public key at `~/.ssh/cloud_lab.pub`.
2. Create an OCI API key: Console > Profile > API keys > Add API key. Save the config snippet to `~/.oci/config`, and set `key_file` to the full path of the downloaded key. Use your home region.
3. Copy a Cloudflare Tunnel token: Zero Trust > Networks > Tunnels.
4. Provision:
   ```sh
   cd tofu
   cp terraform.tfvars.example terraform.tfvars   # tunnel token + alert email
   tofu init
   tofu apply
   ```
5. In the tunnel, add a published application: `ssh.<your-domain>` → `ssh://localhost:22`.
6. Protect it with a Cloudflare Access self-hosted application. Its policy must allow the email of the login method you use.
7. Add this to `~/.ssh/config`, then run `ssh cloudlab`:
   ```
   Host cloudlab
     HostName ssh.<your-domain>
     User ubuntu
     ProxyCommand cloudflared access ssh --hostname %h
   ```

## Adding an app

1. Write a `compose.yaml` that publishes the app on localhost only, e.g. `ports: ["127.0.0.1:8080:80"]`. The image must support `linux/arm64`.
2. Deploy it:
   ```sh
   ssh cloudlab "mkdir -p ~/apps"
   scp -r <app> cloudlab:~/apps/
   ssh cloudlab "cd ~/apps/<app> && docker compose up -d"
   ```
3. In the tunnel, add a published application: `<app>.<your-domain>` → `http://localhost:8080`.
4. Optional: protect it with a Cloudflare Access application, as for SSH.
