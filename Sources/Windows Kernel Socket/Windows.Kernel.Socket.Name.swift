#if os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel_Socket

    extension Windows.Kernel.Socket {

        /// The names of a socket's two ends: the address it is bound to, and the address of its peer.
        public enum Name {}
    }

    extension Windows.Kernel.Socket.Name {

        /// The local address the socket is bound to (`getsockname`).
        public static func local(
            _ socket: borrowing Windows.Kernel.Socket.Descriptor
        ) throws(Windows.Kernel.Socket.Error) -> Windows.Kernel.Socket.Address.Storage {
            try Microsoft.Windows.`32`.Kernel.Socket.localAddress(socket)
        }

        /// The address of the connected peer (`getpeername`).
        public static func peer(
            _ socket: borrowing Windows.Kernel.Socket.Descriptor
        ) throws(Windows.Kernel.Socket.Error) -> Windows.Kernel.Socket.Address.Storage {
            try Microsoft.Windows.`32`.Kernel.Socket.peerAddress(socket)
        }
    }
#endif
