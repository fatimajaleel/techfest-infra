import json
import subprocess
from pathlib import Path

# Locate project and Terraform directories
project_dir = Path(__file__).resolve().parent.parent
terraform_dir = project_dir / "terraform"

# Fetch EC2 public IPs from Terraform outputs
result = subprocess.run(
    [
        "terraform",
        f"-chdir={terraform_dir}",
        "output",
        "-json",
        "instance_public_ips",
    ],
    capture_output=True,
    text=True,
    check=True,
)
ips = json.loads(result.stdout)

# Path to SSH private key
key_path = Path.home() / ".ssh" / "techfest-key"

# Build Ansible inventory
inventory = ["[web]"]
for index, ip in enumerate(ips, start=1):
    inventory.append(f"web{index} ansible_host={ip}")

inventory.extend(
    [
        "",
        "[web:vars]",
        "ansible_user=ubuntu",
        f"ansible_ssh_private_key_file={key_path}",
        "ansible_python_interpreter=/usr/bin/python3",
    ]
)

inventory_path = Path(__file__).parent / "inventory.ini"
inventory_path.write_text("\n".join(inventory) + "\n")

print("Ansible inventory created successfully.")
print(inventory_path.read_text())