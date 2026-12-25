#if Socket && os(Windows)
    public import Standard_Library_Extensions_Span
    public import Windows
    public import Microsoft_Windows_32_Kernel_Socket

    extension Windows.Kernel {

        public enum Socket: Sendable {}
    }

    extension Windows.Kernel.Socket {

        public typealias Descriptor = Microsoft.Windows32.Kernel.Socket.Descriptor
    }

#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func accept(
            _ socket: borrowing Descriptor
        ) throws(Error) -> Descriptor {
            try Microsoft.Windows32.Kernel.Socket.accept(socket)
        }
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Address = Microsoft.Windows32.Kernel.Socket.Address
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func bind(
            _ socket: borrowing Descriptor,
            address: Address.Storage
        ) throws(Error) {
            try Microsoft.Windows32.Kernel.Socket.bind(socket, address: address)
        }
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Connect = Microsoft.Windows32.Kernel.Socket.Connect
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Error = Microsoft.Windows32.Kernel.Socket.Error
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Family = Microsoft.Windows32.Kernel.Socket.Family
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias OptionLevel = Microsoft.Windows32.Kernel.Socket.OptionLevel
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias OptionName = Microsoft.Windows32.Kernel.Socket.OptionName
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func receive(
            _ socket: borrowing Descriptor,
            into span: inout Span<UInt8>.Mutable,
            flags: ReceiveOptions = .none
        ) throws(Error) -> (count: Cardinal, address: Address.Storage) {
            try Microsoft.Windows32.Kernel.Socket.receive(socket, into: &span, flags: flags)
        }
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias ReceiveOptions = Microsoft.Windows32.Kernel.Socket.ReceiveOptions
    }
#endif

#if Socket && os(Windows)
    public import Cardinal
    public import Windows

    extension Windows.Kernel.Socket {

        public static func send(
            _ socket: borrowing Descriptor,
            from span: Swift.Span<UInt8>,
            to address: Address.Storage,
            flags: SendOptions = .none
        ) throws(Error) -> Cardinal {
            try Microsoft.Windows32.Kernel.Socket.send(socket, from: span, to: address, flags: flags)
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "send(_:from:to:flags:) returns the count as a Cardinal")
        public static func send(
            _ socket: borrowing Descriptor,
            from span: Swift.Span<UInt8>,
            to address: Address.Storage,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            let count = try Microsoft.Windows32.Kernel.Socket.send(socket, from: span, to: address, flags: flags)
            return Int(count.rawValue)
        }
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias SendOptions = Microsoft.Windows32.Kernel.Socket.SendOptions
    }
#endif

#if Socket && os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Accept = Microsoft.Windows32.Kernel.Socket.Accept

        public typealias Backlog = Microsoft.Windows32.Kernel.Socket.Backlog

        public typealias Kind = Microsoft.Windows32.Kernel.Socket.Kind

        public typealias Shutdown = Microsoft.Windows32.Kernel.Socket.Shutdown
    }
#endif
