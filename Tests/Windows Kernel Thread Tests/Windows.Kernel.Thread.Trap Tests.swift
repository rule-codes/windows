#if os(Windows)
    import Cardinal
    import Testing
    import Windows
    import Windows_Kernel_Thread

    @Suite
    struct `Windows.Kernel.Thread.Trap Tests` {
        @Test
        func `A thread that Windows refuses is an error of spawn`() {
            let options = Windows.Kernel.Thread.Spawn.Options(stack: .init(size: 0x4000_0000_0000_0000))
            #expect(throws: Windows.Kernel.Thread.Error.self) {
                _ = try Windows.Kernel.Thread.spawn(options) {}
            }
        }

        @Test
        func `A thread that Windows refuses stops the program in trap`() async {
            await #expect(processExitsWith: .failure) {
                let options = Windows.Kernel.Thread.Spawn.Options(stack: .init(size: 0x4000_0000_0000_0000))
                _ = Windows.Kernel.Thread.trap(options) {}
            }
        }
    }
#endif
