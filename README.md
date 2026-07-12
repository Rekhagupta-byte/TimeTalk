# TimeTalk ⏱️📡

An interactive Flutter app built for a hackathon that takes users on a journey through the evolution of communication — from Morse code to telephones to modern messaging — letting them experience how the same message would have been sent in each era.

## Concept

Communication has changed dramatically across history. TimeTalk brings that evolution to life by letting users type a message and see it transformed into the communication style of different eras — starting with Morse code and moving through the timeline of how humans have talked to each other over time.

## Features

- **Multiple Communication Eras** — Covers Morse code, telegraph, telephone, SMS, and modern messaging apps
- **Interactive Message Conversion** — Type any message and see it instantly converted into the format of a selected era
- **Fun Facts & History Snippets** — Each era comes with bite-sized historical facts, adding context to how communication has evolved
- **Realistic Transmission Delay** — Simulates the actual time it would have taken to send a message in each era (e.g. Morse code being slower than modern messaging), using timed delays to make the difference in speed tangible
- **Cross-Era Conversation Simulation** — The standout feature: one "person" represents a Morse code-era user and another represents a modern-era user, both on the same screen and device. The Morse-era person types in Morse code, which is automatically converted and displayed to the modern-era person in plain English — simulating what a conversation between two different eras of communication would actually look like

## Tech Stack

- **Framework:** Flutter (Dart)

## How It Works

1. User types a message into the app
2. User selects a communication era — Morse code, telegraph, telephone, SMS, or modern messaging
3. The app converts and displays the message in that era's format, with a fun fact about the era shown alongside
4. A simulated transmission delay plays out based on how long that era's technology would have realistically taken
5. In the cross-era conversation mode, a Morse-era "sender" and a modern-era "receiver" exchange messages on the same screen — the Morse input is converted live into plain English for the modern-era side, and vice versa

## Getting Started

### Prerequisites

- Flutter SDK installed ([installation guide](https://docs.flutter.dev/get-started/install))

### Installation

```bash
git clone https://github.com/Rekhagupta-byte/TimeTalk.git
cd TimeTalk
flutter pub get
flutter run
```

## Project Background

Built solo for a hackathon, with the goal of demonstrating the evolution of communication in an interactive, hands-on way — letting users feel the difference in speed and format between eras rather than just reading about it.

## Future Improvements

- [ ] Audio playback for Morse code (actual beeps) to make it more immersive
- [ ] Visual animations for each era's transmission style
- [ ] More eras (e.g. smoke signals, semaphore, email)
- [ ] Multiplayer mode across two devices instead of one screen

## Author

**Rekha** ([@Rekhagupta-byte](https://github.com/Rekhagupta-byte))

---

*Built to make the history of communication something you can experience, not just read about.*
