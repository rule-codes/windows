#if Socket && os(Windows)
    public import Memory
    public import Microsoft_Windows_32_Kernel_Socket
    public import Windows_Kernel_File
    public import Windows_Kernel_Socket

    extension Windows.Kernel.Completion.Submission {

        public enum Opcode: Sendable {

            case noOperation

            case read(
                address: Memory.Address,
                length: Memory.Address.Count,
                offset: Windows.Kernel.File.Offset
            )

            case write(
                address: Memory.Address,
                length: Memory.Address.Count,
                offset: Windows.Kernel.File.Offset
            )

            // SOURCE: Microsoft Win32 API, mswsock.h, AcceptEx
            case accept(family: Windows.Kernel.Socket.Family)

            case connect(address: Windows.Kernel.Socket.Address.Storage)

            case send(
                address: Memory.Address,
                length: Memory.Address.Count
            )

            case receive(
                address: Memory.Address,
                length: Memory.Address.Count,
                flags: Windows.Kernel.Socket.ReceiveOptions = .none
            )

            case cancel(target: Windows.Kernel.Completion.Token)
        }
    }
#endif
