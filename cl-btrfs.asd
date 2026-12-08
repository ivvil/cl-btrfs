;;;; cl-btrfs.asd

(asdf:defsystem #:cl-btrfs
  :description "A libbtrfs wrapper"
  :author "Iván Villagrasa <ivvil412@shft.dev>"
  :license  "GPL-3.0-or-later"
  :version "0.0.1"
  :defsystem-depends-on (:cffi-grovel)
  :depends-on (:cffi :cffi-toolchain)
  :serial t
  :components ((:file "package")
			   (:cffi-grovel-file "btrfs-types")
               (:file "btrfs-funs")
			   (:file "btrfs")))

(asdf:defsystem #:cl-btrfs/tests
  :author "Iván Villagrasa <ivvil412@shft.dev>"
  :license  "GPL-3.0-or-later"
  :version "0.0.1"
  :depends-on (:fiveam
			   :cl-btrfs
			   :com.inuoe.jzon)
  :serial t
  :components ((:module "test"
				:serial t
				:components ((:file "package")
							 (:file "logic")
							 (:file )))))

