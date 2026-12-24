1. Install `https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice` in a matching (!) version
2. If not already present: Copy files from this directory to `/Library/LaunchDaemons/`
3. `chown root:wheel` the files.
4. Enable with `sudo launchctl enable system/<filename>`
5. Start `sudo kanata-tray` manually somewhere (could not get it to work as a service, yet)
