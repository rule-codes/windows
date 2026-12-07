#if os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel_File

    extension Windows.Kernel {

        public enum File: Sendable {}
    }

    extension Windows.Kernel.File {

        public typealias Attributes = Microsoft.Windows.`32`.Kernel.File.Attributes

        public typealias Chown = Microsoft.Windows.`32`.Kernel.File.Chown

        public typealias Delete = Microsoft.Windows.`32`.Kernel.File.Delete

        public typealias Flush = Microsoft.Windows.`32`.Kernel.File.Flush

        public typealias Handle = Microsoft.Windows.`32`.Kernel.File.Handle

        public typealias Move = Microsoft.Windows.`32`.Kernel.File.Move

        public typealias Offset = Microsoft.Windows.`32`.Kernel.File.Offset

        public typealias Open = Microsoft.Windows.`32`.Kernel.File.Open

        public typealias Permissions = Microsoft.Windows.`32`.Kernel.File.Permissions

        public typealias Seek = Microsoft.Windows.`32`.Kernel.File.Seek

        public typealias Size = Microsoft.Windows.`32`.Kernel.File.Size

        public typealias Stats = Microsoft.Windows.`32`.Kernel.File.Stats

        public typealias Times = Microsoft.Windows.`32`.Kernel.File.Times
    }

#endif
