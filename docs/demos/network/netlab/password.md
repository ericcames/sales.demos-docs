# Get the Lab Password

All four devices use the user `admin` and the same password. It's in your vault
file as `netlab_password`. Neither way below shows it on screen.

Run these on your laptop. If your `sales.demos` folder is somewhere else, change
the `cd` line. On another environment, change `sandbox` to its name.

## Copy it to the clipboard

Best for a demo: paste it when `ssh` asks.

=== "Fedora"

    ```bash
    cd ~/git-repos/sales.demos
    ansible-vault view playbooks/group_vars/all/secrets.yml \
      --vault-id sales.demos@~/secrets/.vault_pass_sales_demos \
      | python3 -c "import sys,yaml; print(yaml.safe_load(sys.stdin)['env_secrets']['sandbox']['netlab_password'], end='')" \
      | wl-copy
    ```

=== "Mac"

    ```bash
    cd ~/git-repos/sales.demos
    ansible-vault view playbooks/group_vars/all/secrets.yml \
      --vault-id sales.demos@~/secrets/.vault_pass_sales_demos \
      | python3 -c "import sys,yaml; print(yaml.safe_load(sys.stdin)['env_secrets']['sandbox']['netlab_password'], end='')" \
      | pbcopy
    ```

In a Fedora terminal, paste with **Ctrl+Shift+V**. Nothing appears as you paste a
password. Press Enter.

Clear the clipboard when you're done: `wl-copy --clear` on Fedora, or
`pbcopy < /dev/null` on a Mac.

## Load it into the terminal session

Best for logging in several times: nothing to paste. It needs `sshpass`
(`sudo dnf install sshpass` on Fedora).

```bash
cd ~/git-repos/sales.demos
export SSHPASS="$(ansible-vault view playbooks/group_vars/all/secrets.yml \
  --vault-id sales.demos@~/secrets/.vault_pass_sales_demos \
  | python3 -c "import sys,yaml; print(yaml.safe_load(sys.stdin)['env_secrets']['sandbox']['netlab_password'], end='')")"
```

Then put `sshpass -e` in front of any login:

```bash
sshpass -e ssh -o PubkeyAuthentication=no -o StrictHostKeyChecking=accept-new \
  -o ServerAliveInterval=30 -p 2322 admin@<lab_fqdn>
```

`ServerAliveInterval=30` stops a quiet login from freezing.

Only this terminal window has the password, along with anything you start from
it. Close the window or run `unset SSHPASS` to forget it.

## After the lab restarts

The devices make new SSH keys each time the lab starts, so your laptop's saved ones stop
matching. Run this once, from your main `sales.demos` folder, and `ssh` refreshes them for you
from then on:

```bash
./utilities/netlab-ssh-keys.sh --install
```

It adds an entry to `~/.ssh/config`. To refresh them by hand instead, give it the lab's name:

```bash
./utilities/netlab-ssh-keys.sh <lab_fqdn>
```

SSH still checks every key. The script gets the new ones from the lab server, using your demo
SSH key (`~/.ssh/sales_demos_rsa`, or set `SALES_DEMOS_SSH_KEY`).

## If it doesn't work

| Symptom | Do this |
|---|---|
| `REMOTE HOST IDENTIFICATION HAS CHANGED`, or `sshpass` stops without a message | The devices make new SSH keys each time the lab starts. [Refresh them](#after-the-lab-restarts) |
| `Unable to read source file` | You're not in your `sales.demos` folder. Fix the `cd` line and run it again |
| `KeyError: 'netlab_password'` | Your vault file has no lab password yet. See [If you want to run it live](README.md#if-you-want-to-run-it-live) |
| The password is refused | The device is still starting. Cisco is slowest, at about four minutes |
| An open login freezes and ignores typing | The connection dropped while it was idle. Press Enter, type `~.`, and log in again |
| A new login hangs | The lab is stopped, or your laptop's address changed. See the [run sheet](run-sheet.md#recovery-moves) |
