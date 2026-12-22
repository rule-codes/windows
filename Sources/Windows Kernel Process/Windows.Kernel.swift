#if os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel_Process

    extension Windows.Kernel {

        public typealias Process = Microsoft.Windows32.Kernel.Process
    }
#endif
