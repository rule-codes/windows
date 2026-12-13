#if Socket && os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel_Socket

    extension Windows.Kernel.Socket {

        public enum Name {}
    }

    extension Windows.Kernel.Socket.Name {

        public static func local(
            _ socket: borrowing Windows.Kernel.Socket.Descriptor
        ) throws(Windows.Kernel.Socket.Error) -> Windows.Kernel.Socket.Address.Storage {
            try Microsoft.Windows.`32`.Kernel.Socket.localAddress(socket)
        }

        public static func peer(
            _ socket: borrowing Windows.Kernel.Socket.Descriptor
        ) throws(Windows.Kernel.Socket.Error) -> Windows.Kernel.Socket.Address.Storage {
            try Microsoft.Windows.`32`.Kernel.Socket.peerAddress(socket)
        }
    }
#endif
