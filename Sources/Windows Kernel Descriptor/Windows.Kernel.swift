public import Microsoft_Windows_32

#if os(Windows)
    @_spi(Syscall) public import Windows_32_Kernel
#endif

extension Microsoft_Windows_32::Windows {

    public enum Kernel: Sendable {}
}

#if os(Windows)

    extension Windows.Kernel {

        public typealias Descriptor = Windows.`32`.Kernel.Descriptor
    }

#endif
