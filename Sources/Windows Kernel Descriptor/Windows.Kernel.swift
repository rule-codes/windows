#if os(Windows)
    public import Microsoft_Windows_32
    @_spi(Syscall) public import Microsoft_Windows_32_Kernel
#endif

extension Windows {

    public enum Kernel: Sendable {}
}

#if os(Windows)

    extension Windows.Kernel {

        public typealias Descriptor = Microsoft.Windows.`32`.Kernel.Descriptor
    }

#endif
