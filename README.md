# Wikipedia Reader 📚

A sleek and efficient Flutter application that lets you explore the vast knowledge of Wikipedia through random article summaries. Perfect for learning something new every day!

## 🚀 Features

- **Random Explorations**: Discover fascinanting topics with a single tap.
- **Clean UI**: Minimalist design focused on readability.
- **Rich Summaries**: Get the essence of any article with extracted text and descriptions.
- **Cross-Platform**: Built with Flutter for a consistent experience across Web, Android, iOS, and Desktop.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **Language**: [Dart](https://dart.dev)
- **API**: [Wikipedia REST API](https://en.wikipedia.org/api/rest_v1/)
- **Packages**:
  - `http`: For network requests.
  - `wikipedia`: For Wikipedia-specific data handling.

## 📦 Installation & Setup

1. **Prerequisites**:
   - Ensure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
   - A code editor (VS Code, Android Studio, or IntelliJ).

2. **Clone the repository**:

   ```bash
   git clone https://github.com/your-username/wikipedia_reader.git
   cd wikipedia_reader
   ```

3. **Install dependencies**:

   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📂 Project Structure

- `lib/main.dart`: Entry point and main UI logic using `ArticleViewModel`.
- `lib/models/`: Contains data models like `Summary` and `TitlesSet` for API response handling.

## 🤝 Contributing

Contributions are welcome! Feel free to open issues or submit pull requests to improve the app.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
