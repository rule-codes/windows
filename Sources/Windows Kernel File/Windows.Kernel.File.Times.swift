#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Times {}
    }

    extension Windows.Kernel.File.Times {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Times.Error
    }

    extension Windows.Kernel.File.Times {

        @inlinable
        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            at path: borrowing Path.Borrowed,
            symbolicLink: Windows.Kernel.Link.Symbolic.Following = .followed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Times.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Times.set(
                access: accessTime,
                modification: modificationTime,
                at: path,
                symbolicLink: symbolicLink == .followed ? .followed : .unfollowed
            )
        }

        @inlinable
        public static func set(
            access accessTime: Time::Time.Instant,
            modification modificationTime: Time::Time.Instant,
            on descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Times.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Times.set(
                access: accessTime,
                modification: modificationTime,
                on: descriptor
            )
        }
    }

#endif
