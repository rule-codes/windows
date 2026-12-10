#if os(Windows)
    @_spi(Syscall) public import Microsoft_Windows_32_Kernel

    extension Windows.Kernel {

        public typealias Descriptor = Microsoft.Windows.`32`.Kernel.Descriptor
    }

#endif
