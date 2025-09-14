# Ruggine Online Chat

**Ruggine Online Chat** is a cross-platform messaging application built to deliver a smooth, responsive, and secure real-time chat experience.

The project is developed with a modern full-stack architecture, combining the performance of **Rust** on the backend with the flexibility of **Flutter** on the frontend. The application is currently available for both **Android** and **Windows** platforms.

---

## 🛠 Installation Guide

To run **Ruggine Online Chat** locally, make sure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable), Dart SDK
- [Rust](https://www.rust-lang.org/tools/install)
- Diesel CLI and Sqlite3
- Android Studio (for emulator/device) or Visual Studio (for Windows desktop support)

### 1. Clone the repository

```bash
git clone https://github.com/PdS2425-C2/G60
cd G60
```

### 2. Backend Setup
Navigate to the project directory:
   ```bash
   cd backend
   ```
Install dependencies:
   ```bash
   cargo build
   ```
Start the server:
   ```bash
   cargo run
   ```

### 3. Client Setup
Navigate to the client directory:
   ```bash
   cd client/ruggine_client
   ```
Install dependencies:
   ```bash
   flutter pub get
   ```
Run the application:
   ```bash
   flutter run
   ```


## 📖 User Guide

Once the app is running, users can interact with **Ruggine Online Chat** through several intuitive screens.

### 🔐 Login Screen

- Enter your credentials to access the system.
- If you don't have an account, registration is typically handled externally or via admin setup.

### 🏠 Home Screen

- View **open chats** and **incoming chat invitations**
- Accept or decline chat invitations
- Tap on a chat to open the conversation

### ➕ New Chat Screen

- Create a new chat
- Specify the chat name
- Invite one or more users by their names

### 💬 Chat Screen

- See the full message history of the selected chat
- Messages are received and displayed **in real time** via WebSocket
- Send new messages instantly
- Invite additional participants to the chat

### ✅ Available User Actions

- Create new chats  
- View and manage chat invitations  
- Accept or refuse chat requests  
- Send and receive messages in real time  
- Invite users to existing chats  

## 🛠 Architectural Overview
For a better understaing of the architecture of the system, more details can be found in the presentation located in the docs folder of the repo.

## Frontend – Flutter (Android & Windows)

The client is developed using **Flutter**, structured with the **MVVM (Model-View-ViewModel)** architectural pattern to ensure modularity and testability.

Key features of the frontend:

- Built for **Android** and **Windows** platforms
- Reactive and efficient UI using **Provider** and **Consumer** from the Flutter ecosystem
- Clean separation of concerns with `ViewModels` handling business logic
- Polished user interface with a focus on user experience
- Multiple screens including login, chat overview, and active conversation views

---

## Backend – Rust with Actix and Diesel

The server-side component is implemented in **Rust**, using robust and high-performance libraries to manage WebSocket communication and data persistence.

Main technologies and responsibilities:

- **Actix Web** for HTTP and WebSocket handling
- **WebSocket protocol** used for real-time chat functionality
- **Diesel ORM** integrated with **SQLite** for lightweight database management
- **Session-based authentication** using secure HTTP cookies

---

## Tested Platform Support

- ✅ Android
- ✅ Windows Desktop

---

## Screenshots

## 📷 Screenshots

> Below are two example screenshots showcasing the main views of the application. More screenshots in /doc/screenshots

- **Home Screen** – clean design, user-friendly interaction  

  ![Login Screen](doc/screenshots/ScreenCaucasico.png)

- **Chat Screen** – real-time messages with clear layout and styling  

  <img src="doc/screenshots/Screenshot_20250914_173614.png" alt="Chat Screen" width="280"/>


---

## 🚀 Project Status

Ruggine Online Chat is currently under active development. Core features are implemented, and testing is ongoing to ensure cross-platform reliability.

If you're interested in helping improve the project or have ideas to share, please feel free to get in touch.

## 👥 Authors

- [Davide Reverberi](https://github.com/DaddaRev)
- [Simone Iachino](https://github.com/IlSic)
- [Pietro Iachino](https://github.com/PietroIachino)
- [Matteo Guidetti](https://github.com/GuidettiMatteo)


