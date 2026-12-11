#if os(Windows)

    extension Windows.Kernel {

        public typealias Device = Microsoft.Windows.`32`.Kernel.Device
    }

    extension Windows.Kernel {

        public typealias Inode = Microsoft.Windows.`32`.Kernel.Inode
    }

#endif
