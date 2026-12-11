#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum Link {}
    }

    extension Windows.Kernel.Link {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Link.Error
    }

    extension Windows.Kernel.Link {

        @inlinable
        public static func create(
            at linkPath: borrowing Path.Borrowed,
            to existingPath: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Link.Error) {
            try Microsoft.Windows.`32`.Kernel.Link.create(at: linkPath, to: existingPath)
        }
    }

    extension Windows.Kernel.Link {

        public typealias Count = Microsoft.Windows.`32`.Kernel.Link.Count
    }

#endif
