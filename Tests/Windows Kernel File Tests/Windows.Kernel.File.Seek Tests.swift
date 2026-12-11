#if os(Windows)
    import Testing
    import Microsoft_Windows_32_Kernel_File
    import Windows_Kernel_File

    enum `Windows.Kernel.File.Seek Tests` {}

    extension `Windows.Kernel.File.Seek Tests` {
        @Suite struct `Windows Kernel File Tests` {
            @Test func `Seek names the Win32 error and origin`() {
                func assertSame<T>(_ facade: T.Type, _ owner: T.Type) {}

                assertSame(
                    Windows.Kernel.File.Seek.Error.self,
                    Microsoft.Windows.`32`.Kernel.File.Seek.Error.self
                )
                assertSame(
                    Windows.Kernel.File.Seek.Whence.self,
                    Microsoft.Windows.`32`.Kernel.File.Seek.Whence.self
                )
            }
        }
    }
#endif
