#if os(Windows)
    public import Windows
    public import Windows_32_Kernel_Process

    extension Windows.Kernel {

        public typealias Process = Microsoft.Windows.`32`.Kernel.Process
    }
#endif
