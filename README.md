# Unsleep

Keep a Mac awake for a set time, even after closing Terminal. Unsleep asks for administrator access and sends a reminder every hour while the timer is active.

## Install on macOS

Run these commands in zsh.

```sh
git clone https://github.com/arjuna-dev/unsleep.git
cd unsleep
mkdir -p "$HOME/.config/unsleep"
install -m 755 unsleep "$HOME/.config/unsleep/unsleep"
cat >> ~/.zshrc <<'ZSH'
unsleep() { "$HOME/.config/unsleep/unsleep" "$@" }
resleep() { unsleep off }
ZSH
```

Open a new Terminal window. For updates, run `git pull` in the repository and repeat the install command.

## Usage

```sh
unsleep             # 8 hours
unsleep 3           # 3 hours
unsleep 3.5         # 3 hours and 30 minutes
unsleep .5          # 30 minutes
unsleep status      # Show whether sleep is disabled and how much time remains
unsleep off         # Restore normal sleep
unsleep 0           # Same as off
resleep             # Same as off
unsleep -h          # Show help
```

Run `unsleep status` without a password. For example, you might see `Unsleep is running. 3h 29m 58s remaining.` If sleep was disabled without a timer, the command reports that separately. Checking status leaves the session unchanged.

A new timer replaces the previous one. Durations round up to whole seconds. The usual maximum is 24 hours. For longer sessions, use `unsleep -f 25` or `unsleep -force 25`. Both require a number above 24. The timer still ends automatically.

## How it works

Unsleep uses the system wide macOS setting `pmset -a disablesleep` on battery and external power. The display may still turn off. Keep the Mac ventilated and stop the timer before packing it away.

A system job at `/Library/LaunchDaemons/local.unsleep.timer.plist` stores the deadline and restores sleep at expiry. It checks the clock at least once a minute while running. After a reboot it uses the original deadline. Notifications depend on macOS notification permissions and an active login.

Stopping or reaching the deadline sets `disablesleep` to zero, even if it was already enabled before starting. Other apps can still keep the Mac awake. If upgrading from the old reminder script, start a timer or run `unsleep off` to clear the old session.

## Test and remove

Run `zsh test.zsh` to check argument handling, the job file and a short timer with simulated power commands.

To uninstall, run `unsleep off`, remove the two functions from `~/.zshrc` and delete `~/.config/unsleep/unsleep`.
