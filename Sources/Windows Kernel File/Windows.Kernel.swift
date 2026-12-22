#if os(Windows)

    extension Windows.Kernel {

        public typealias Device = Microsoft.Windows32.Kernel.Device
    }

    extension Windows.Kernel {

        public typealias Inode = Microsoft.Windows32.Kernel.Inode
    }

#endif
