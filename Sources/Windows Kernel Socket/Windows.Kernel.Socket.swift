#if os(Windows)
    public import Standard_Library_Extensions_Span
    public import Windows
    public import Microsoft_Windows_32_Kernel_Socket

    extension Windows.Kernel {

        public enum Socket: Sendable {}
    }

    extension Windows.Kernel.Socket {

        public typealias Descriptor = Microsoft.Windows.`32`.Kernel.Socket.Descriptor
    }

#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func accept(
            _ socket: borrowing Descriptor
        ) throws(Error) -> Descriptor {
            try Microsoft.Windows.`32`.Kernel.Socket.accept(socket)
        }
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Address = Microsoft.Windows.`32`.Kernel.Socket.Address
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func bind(
            _ socket: borrowing Descriptor,
            address: Address.Storage
        ) throws(Error) {
            try Microsoft.Windows.`32`.Kernel.Socket.bind(socket, address: address)
        }
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Connect = Microsoft.Windows.`32`.Kernel.Socket.Connect
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Socket.Error
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias Family = Microsoft.Windows.`32`.Kernel.Socket.Family
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias OptionLevel = Microsoft.Windows.`32`.Kernel.Socket.OptionLevel
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias OptionName = Microsoft.Windows.`32`.Kernel.Socket.OptionName
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public static func receive(
            _ socket: borrowing Descriptor,
            into span: inout Span<UInt8>.Mutable,
            flags: ReceiveOptions = .none
        ) throws(Error) -> (count: Int, address: Address.Storage) {
            try Microsoft.Windows.`32`.Kernel.Socket.receive(socket, into: &span, flags: flags)
        }
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias ReceiveOptions = Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions
    }
#endif

#if os(Windows)
    public import Cardinal
    public import Windows

    extension Windows.Kernel.Socket {

        /// Sends the bytes of `span` to `address` and returns the count of bytes sent.
        public static func send(
            _ socket: borrowing Descriptor,
            from span: Swift.Span<UInt8>,
            to address: Address.Storage,
            flags: SendOptions = .none
        ) throws(Error) -> Cardinal {
            let count = try Microsoft.Windows.`32`.Kernel.Socket.send(socket, from: span, to: address, flags: flags)
            return Cardinal(UInt(clamping: count))
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "send(_:from:to:flags:) returns the count as a Cardinal")
        public static func send(
            _ socket: borrowing Descriptor,
            from span: Swift.Span<UInt8>,
            to address: Address.Storage,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            try Microsoft.Windows.`32`.Kernel.Socket.send(socket, from: span, to: address, flags: flags)
        }
    }
#endif

#if os(Windows)
    public import Windows

    extension Windows.Kernel.Socket {

        public typealias SendOptions = Microsoft.Windows.`32`.Kernel.Socket.SendOptions
    }
#endif
