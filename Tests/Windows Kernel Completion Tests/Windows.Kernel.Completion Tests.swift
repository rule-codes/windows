#if Socket && os(Windows)
    import Cardinal
    import Clock
    import Error
    import Memory
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Socket
    import Standard_Library_Extensions_Test_Support
    import Tagged
    import Testing
    import Windows
    import Windows_Kernel_Completion
    import Windows_Kernel_File
    import Windows_Kernel_Socket

    @Suite(.hang)
    struct `Windows.Kernel.Completion Tests` {
        typealias Completion = Windows.Kernel.Completion
        typealias Socket = Microsoft.Windows32.Kernel.Socket

        static func collect(
            _ count: Int,
            from completion: borrowing Completion
        ) throws -> [Completion.Token: Int32] {
            var results: [Completion.Token: Int32] = [:]
            while results.count < count {
                _ = try completion.wait { results[$0.token] = $0.result.rawValue }
            }
            return results
        }

        static func datagram() throws -> Socket.Descriptor {
            let socket = try Socket.Overlapped.create(family: .inet, type: .datagram)
            try Socket.bind(socket, address: .loopback())
            return socket
        }

        @Test(arguments: [0, 1_048_577, .max] as [Cardinal])
        func `A capacity outside 1 through 1,048,576 is refused`(capacity: Cardinal) {
            #expect(throws: Completion.Error.platform(.win32(87))) {
                _ = try Completion.port(capacity: capacity)
            }
        }

        @Test
        func `A capacity of one takes one operation at a time`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let bytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 1, alignment: 1)
            defer { unsafe bytes.deallocate() }
            let address = unsafe Memory.Address(try #require(bytes.baseAddress))

            let completion = try Completion.port(capacity: 1)
            let socket = try Self.datagram()
            try completion.attach(socket)
            try completion.submit(.init(opcode: .receive(address: address, length: 1), token: 1), target: socket)
            #expect(throws: Completion.Error.submissionQueueFull) {
                try completion.submit(.init(opcode: .receive(address: address, length: 1), token: 2), target: socket)
            }
            try completion.submit(.init(opcode: .cancel(target: 1), token: 3))
            #expect(try Self.collect(2, from: completion) == [1: -995, 3: 0])
            completion.close()
        }

        @Test
        func `A cancel of an operation that is not there answers not found`() throws {
            let completion = try Completion.port()
            try completion.submit(.init(opcode: .cancel(target: 7), token: 1))
            #expect(try Self.collect(1, from: completion) == [1: -1168])
            completion.close()
        }

        @Test
        func `A transfer longer than a completion can count fails and is not started`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let bytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 1, alignment: 1)
            defer { unsafe bytes.deallocate() }
            let address = unsafe Memory.Address(try #require(bytes.baseAddress))
            let length: Memory.Address.Count = 2_147_483_648

            let results = try Self.refused(address: address, length: length)
            #expect(results == [1: -87, 2: -87, 3: -87, 4: -87])
        }

        @Test
        func `A transfer of bytes at the null address fails and is not started`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let results = try Self.refused(address: Memory.Address(_unchecked: 0), length: 1)
            #expect(results == [1: -87, 2: -87, 3: -87, 4: -87])
        }

        static func refused(
            address: Memory.Address,
            length: Memory.Address.Count
        ) throws -> [Completion.Token: Int32] {
            let completion = try Completion.port()
            let pipe = try Windows.Kernel.Pipe.pipe()
            let socket = try datagram()
            try completion.submit(
                .init(opcode: .read(address: address, length: length, offset: 0), token: 1),
                target: pipe.read
            )
            try completion.submit(
                .init(opcode: .write(address: address, length: length, offset: 0), token: 2),
                target: pipe.write
            )
            try completion.submit(.init(opcode: .receive(address: address, length: length), token: 3), target: socket)
            try completion.submit(.init(opcode: .send(address: address, length: length), token: 4), target: socket)
            let results = try collect(4, from: completion)
            completion.close()
            return results
        }

        @Test
        func `The earliest deadline has passed`() throws {
            let completion = try Completion.port()
            let end = try completion.wait(until: .at(.init(offset: Duration(attoseconds: .min)))) { _ in }
            #expect(end == .deadline)
            completion.close()
        }

        @Test
        func `The latest deadline waits for a wakeup`() throws {
            let completion = try Completion.port()
            completion.wakeup.wake()
            let end = try completion.wait(until: .at(.init(offset: Duration(attoseconds: .max)))) { _ in }
            #expect(end == .wakeup)
            completion.close()
        }

        @Test
        func `A drain inside a visitor loses no event`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let bytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 5, alignment: 1)
            defer { unsafe bytes.deallocate() }
            let base = unsafe try #require(bytes.baseAddress)

            let completion = try Completion.port()
            let receiver = try Self.datagram()
            let target = try Socket.localAddress(receiver)
            let sender = try Self.datagram()
            try completion.attach(receiver)
            for index in 0..<5 {
                let address = unsafe Memory.Address(base + index)
                let token = Completion.Token(UInt64(index))
                try completion.submit(
                    .init(opcode: .receive(address: address, length: 1), token: token),
                    target: receiver
                )
            }
            let message: [UInt8] = [9]
            for _ in 0..<3 {
                _ = try Windows.Kernel.Socket.send(sender, from: message.span, to: target) as Cardinal
            }

            var tokens: [Completion.Token] = []
            var failure: Windows.Kernel.Socket.Error?
            while tokens.count < 5, failure == nil {
                _ = try completion.wait { event in
                    tokens.append(event.token)
                    guard tokens.count == 1 else { return }
                    do throws(Windows.Kernel.Socket.Error) {
                        for _ in 0..<2 {
                            _ = try Windows.Kernel.Socket.send(sender, from: message.span, to: target) as Cardinal
                        }
                    } catch {
                        failure = error
                    }
                    completion.drain { tokens.append($0.token) }
                }
            }
            #expect(failure == nil)
            #expect(tokens.sorted { $0.underlying < $1.underlying } == [0, 1, 2, 3, 4])
            completion.close()
        }

        @Test
        func `Letting go of a completion ends its operations`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let bytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 1, alignment: 1)
            unsafe bytes[0] = 0
            defer { unsafe bytes.deallocate() }
            let address = unsafe Memory.Address(try #require(bytes.baseAddress))

            let receiver = try Self.datagram()
            let target = try Socket.localAddress(receiver)
            do {
                let completion = try Completion.port()
                try completion.attach(receiver)
                try completion.submit(
                    .init(opcode: .receive(address: address, length: 1), token: 1),
                    target: receiver
                )
            }

            let message: [UInt8] = [9]
            let sent = try Windows.Kernel.Socket.send(Self.datagram(), from: message.span, to: target) as Cardinal
            #expect(sent == 1)
            var received: [UInt8] = [0]
            var span = received.mutableSpan
            let count = try Windows.Kernel.Socket.receive(receiver, into: &span).count
            #expect(count == 1)
            #expect(received == [9])
            #expect(unsafe bytes[0] == 0)
        }

        @Test
        func `Accept, connect, send and receive complete`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }
            let completion = try Completion.port()
            let listener = try Socket.Overlapped.create(family: .inet, type: .stream)
            try Socket.bind(listener, address: .loopback())
            try Socket.listen(listener, backlog: .max)
            try completion.attach(listener)
            let client = try Socket.Overlapped.create(family: .inet, type: .stream)
            try Socket.bind(client, address: .loopback())
            try completion.attach(client)

            try completion.submit(.init(opcode: .accept(family: .inet), token: 1), target: listener)
            let bound = try Socket.localAddress(listener)
            try completion.submit(.init(opcode: .connect(address: bound), token: 2), target: client)
            #expect(try Self.collect(2, from: completion) == [1: 0, 2: 0])

            guard let accepted = completion.accepted(1) else {
                Issue.record("The accept gives its socket")
                return
            }
            let again = completion.accepted(1) == nil
            #expect(again)

            let bytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 8, alignment: 1)
            defer { unsafe bytes.deallocate() }
            unsafe bytes.copyBytes(from: [1, 2, 3, 4, 0, 0, 0, 0] as [UInt8])
            let base = unsafe try #require(bytes.baseAddress)
            let from = unsafe Memory.Address(base)
            let into = unsafe Memory.Address(base + 4)
            try completion.submit(.init(opcode: .receive(address: into, length: 4), token: 3), target: accepted)
            try completion.submit(.init(opcode: .send(address: from, length: 4), token: 4), target: client)
            #expect(try Self.collect(2, from: completion) == [3: 4, 4: 4])
            #expect(unsafe Array(bytes) == [1, 2, 3, 4, 1, 2, 3, 4])
            completion.close()
        }
    }
#endif
