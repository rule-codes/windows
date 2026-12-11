#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Chown {}
    }

    extension Windows.Kernel.File.Chown {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Chown.Error
    }

    extension Windows.Kernel.File.Chown {

        @inlinable
        public static func chown(
            path: borrowing Path.Borrowed,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Microsoft.Windows.`32`.Kernel.File.Chown.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Chown.chown(path: path, uid: uid, gid: gid)
        }

        @inlinable
        public static func lchown(
            path: borrowing Path.Borrowed,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Microsoft.Windows.`32`.Kernel.File.Chown.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Chown.lchown(path: path, uid: uid, gid: gid)
        }

        @inlinable
        public static func fchown(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Microsoft.Windows.`32`.Kernel.File.Chown.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Chown.fchown(descriptor, uid: uid, gid: gid)
        }
    }

#endif
