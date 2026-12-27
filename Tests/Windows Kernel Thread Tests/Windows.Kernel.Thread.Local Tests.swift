#if os(Windows)
    import Testing
    import Windows
    import Windows_Kernel_Thread

    @Suite
    struct `Windows.Kernel.Thread.Local Tests` {
        final class Payload {
            let release: () -> Void

            init(release: @escaping () -> Void = {}) {
                self.release = release
            }

            deinit {
                release()
            }
        }

        @Test
        func `A payload that reads the local while it is let go sees the new one`() throws {
            let local = try Windows.Kernel.Thread.Local<Payload>()
            var seen: [ObjectIdentifier?] = []
            local.value = Payload { seen.append(local.value.map(ObjectIdentifier.init)) }
            let next = Payload()
            local.value = next
            #expect(seen == [ObjectIdentifier(next)])
            #expect(local.value === next)
            local.value = nil
            #expect(local.value == nil)
        }
    }
#endif
