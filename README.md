# apk-puller

Small utility to pull APKs from Android devices / build outputs and organize them locally.

## Features
- Pull APKs from connected Android device/emulator
- Organize output into a consistent local directory

## Prerequisites
- macOS / Linux / Windows with ADB installed and available in PATH
- Appropriate permissions to access connected devices

## Installation
Clone the file and run the script directly. No additional installation is required.

```sh
#Don't forget to set permissions
chmod +x apk-puller.sh
```

## Usage
Examples (adjust to your environment):

# run the script
./apk-puller.sh chrome

# show usage/help
./apk-puller.sh -h
