#if os(Windows)
    public import Cardinal
    public import Microsoft_Windows_32_Kernel
    public import Microsoft_Windows_32_Kernel_Thread
    public import Tagged
    public import Windows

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

        public typealias Affinity = Microsoft.Windows.`32`.Kernel.Thread.Affinity

        public typealias Count = Tagged<Windows.Kernel.Thread, Cardinal>
    }

    extension Windows.Kernel.Thread {

        @inlinable
        public static func sleep(_ duration: Swift.Duration) {
            Microsoft.Windows.`32`.Kernel.Thread.sleep(duration)
        }

        @inlinable
        public static func create(
            _ body: @escaping @Sendable () -> Void
        ) throws(Windows.Kernel.Thread.Error) -> Windows.Kernel.Thread.Handle {
            try Microsoft.Windows.`32`.Kernel.Thread.create(body)
        }

        @inlinable
        public static func yield() {
            Microsoft.Windows.`32`.Kernel.Thread.yield()
        }
    }

#endif
