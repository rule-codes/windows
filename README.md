# windows

Use this package when your code runs on Windows and calls the kernel directly: files, handles, sockets, locks, threads, processes and directory matching.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/windows", branch: "main")`
- `.product(name: "Windows", package: "windows")`
- `.product(name: "Windows Kernel Descriptor", package: "windows")`
- `.product(name: "Windows Kernel File", package: "windows")`
- `.product(name: "Windows Kernel Directory", package: "windows")`
- `.product(name: "Windows Kernel Lock", package: "windows")`
- `.product(name: "Windows Kernel Socket", package: "windows")`, which needs `traits: ["Socket"]` on the `.package` line
- `.product(name: "Windows Kernel Process", package: "windows")`
- `.product(name: "Windows Kernel Thread", package: "windows")`
- `.product(name: "Windows Kernel Completion", package: "windows")`
- `.product(name: "Windows Kernel Environment", package: "windows")`
- `.product(name: "Windows Kernel System", package: "windows")`
- `.product(name: "Windows Kernel Glob", package: "windows")`, which needs `traits: ["Glob"]` on the `.package` line
- `.product(name: "Windows Kernel Identity", package: "windows")`

## Products

- `Windows` (library)
- `Windows Kernel Descriptor` (library)
- `Windows Kernel File` (library)
- `Windows Kernel Directory` (library)
- `Windows Kernel Lock` (library)
- `Windows Kernel Socket` (library)
- `Windows Kernel Process` (library)
- `Windows Kernel Thread` (library)
- `Windows Kernel Completion` (library)
- `Windows Kernel Environment` (library)
- `Windows Kernel System` (library)
- `Windows Kernel Glob` (library)
- `Windows Kernel Identity` (library)

## Traits

- `Glob`
- `Socket`
- `Random`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Windows

- `Windows` (enum)
- `Windows.Kernel` (enum)
- `Windows.Kernel.File` (enum)
