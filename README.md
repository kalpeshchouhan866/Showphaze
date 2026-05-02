# showphaze

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Android Release Configuration

To sign the Android release build, ensure you have the keystore file at the specified location and the following credentials:

| Property | Value |
| --- | --- |
| **Store File** | `../app/signKey.jks` |
| **Store Password** | `Showphaze@1006` |
| **Key Alias** | `key0` |
| **Key Password** | `Showphaze@1006` |

> [!IMPORTANT]
> The `signKey.jks` file should be located in the `android/app` directory.