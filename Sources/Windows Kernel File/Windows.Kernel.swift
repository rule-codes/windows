#if os(Windows)
    public import Windows
    public import Windows_32_Kernel_File

    extension Windows.Kernel {

        public typealias Pipe = Microsoft.Windows.`32`.Kernel.Pipe
    }

#endif
