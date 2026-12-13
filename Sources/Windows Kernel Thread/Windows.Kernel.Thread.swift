#if os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel

    extension Windows.Kernel {

        @frozen public enum Thread: Sendable {}
    }

    extension Windows.Kernel.Thread {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Thread.Error

        public typealias Handle = Microsoft.Windows.`32`.Kernel.Thread.Handle

        public typealias ID = Microsoft.Windows.`32`.Kernel.Thread.ID

        public typealias Mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex

        public typealias Condition = Microsoft.Windows.`32`.Kernel.Thread.Condition

        public typealias Priority = Microsoft.Windows.`32`.Kernel.Thread.Priority

        public typealias Description = Microsoft.Windows.`32`.Kernel.Thread.Description
    }

#endif

#if os(Windows)
    public import Windows
    public import Microsoft_Windows_32_Kernel

    extension Windows.Kernel.Thread {

        @inlinable
        public static func sleep(_ duration: Swift.Duration) {
            Microsoft.Windows.`32`.Kernel.Thread.sleep(duration)
        }
    }

#endif
