# Security

## Design

- **No server and no analytics.** The app connects only to the station address
  you set up.
- **Local addresses only.** The app refuses public IP addresses. Reach your home
  through a VPN, and never open a router port to the station.
- **Digest authentication only.** The station uses plain HTTP on the local
  network. The app refuses Basic authentication, so the password is never sent
  in readable form. Someone who can capture your local traffic could still try
  to guess a weak password offline, so let a password manager create it.
- **Keychain.** The details are stored on this device only and are not part of
  backups. They stay readable after the first unlock, because in the car the
  iPhone is usually locked.
- **Limited user.** The setup rejects the administrator and asks for a user of
  its own, which you can delete at any time in the DoorBird app.
- **No retries.** An opening order is sent once. After a timeout the app asks you
  to look at the gate, because the order may have arrived.

## Know before you use it

- **Siri opens while the iPhone is locked.** Anyone who can make Siri on your
  iPhone respond could open the gate. To prevent it, change
  `authenticationPolicy` in `OpenGateIntent.swift` to
  `.requiresAuthentication`.
- **"API operator" can change station settings.** Turn it off after the setup if
  your firmware still opens the gate without it.
- If you lose the iPhone, delete its user in the DoorBird app and its client in
  your VPN.

## Report a vulnerability

Please do not open a public issue. Use "Report a vulnerability" in the Security
tab of the repository.
