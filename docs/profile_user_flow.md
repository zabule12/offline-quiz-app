# Offline Profile User Flows

## Flow A: First-Time User
```mermaid
flowchart LR
    A1["App Launches (No Profile in SQLite)"] --> A2["ProfileSetupScreen"]
    A2 --> A3["Enter Name, Select Department, Optional ID"]
    A3 --> A4["Tap Continue -> ProfileService.saveProfile()"]
    A4 --> A5["HomeScreen: Welcome, Name - Department"]
    A5 --> A6["Take Quiz -> Result: Name, Department - Score: X%"]
    A6 --> A7["Restart App -> Opens Directly to HomeScreen"]
```

## Flow B: Returning User
```mermaid
flowchart LR
    B1["App Launches"] --> B2["initializeProfile() -> isNew: false"]
    B2 --> B3["Skip Setup -> Open HomeScreen Directly"]
    B3 --> B4["Cached Banner + Full Quiz History & Stats Loaded"]
```

## Flow C: Change Profile
```mermaid
flowchart LR
    C1["Tap Edit Profile (Home AppBar or Settings)"] --> C2["ProfileSetupScreen (Pre-filled Values)"]
    C2 --> C3["Modify Name / Department / Student ID"]
    C3 --> C4["Tap Continue -> saveProfile()"]
    C4 --> C5["Banner, Result Screen, & Progress Update Immediately"]
```

## Flow D: Fresh Start (Reset Profile)
```mermaid
flowchart LR
    D1["Open Profile & Settings Tab"] --> D2["Tap Reset Profile Data"]
    D2 --> D3["Confirm: Delete all quiz history and progress?"]
    D3 --> D4["ProfileService.resetProfile() Clears SQLite Tables"]
    D4 --> D5["App Returns to ProfileSetupScreen (First-Launch State)"]
```
