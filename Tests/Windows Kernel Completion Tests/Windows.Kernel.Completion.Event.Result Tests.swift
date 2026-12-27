#if Socket && os(Windows)
    import Error
    import Testing
    import Windows
    import Windows_Kernel_Completion

    @Suite
    struct `Windows.Kernel.Completion.Event.Result Tests` {
        typealias Result = Windows.Kernel.Completion.Event.Result

        @Test
        func `A failure holds its Win32 code below zero`() {
            let result = Result(failure: .win32(995))
            #expect(result.rawValue == -995)
            #expect(result.value == nil)
            #expect(result.failure?.code == .win32(995))
        }

        @Test(arguments: [0, 0x8000_0000, .max] as [UInt32])
        func `A code no result can hold is the code Windows gives a status it cannot map`(code: UInt32) {
            #expect(Result(failure: .win32(code)).failure?.code == .win32(317))
        }

        @Test
        func `The largest transfer is a success`() {
            let result = Result(bytes: 2_147_483_647)
            #expect(result.value == .max)
            #expect(result.failure == nil)
        }
    }
#endif
