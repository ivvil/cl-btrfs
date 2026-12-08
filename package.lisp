;;;; package.lisp

(defpackage #:cl-btrfs/c-lib
  (:use #:cl #:cffi)
  (:export #:btrfs-util-subvolume-create
		   #:btrfs-util-subvolume-iter-create
		   #:btrfs-util-subvolume-iter-next
		   #:btrfs-util-destroy-subvolume-iterator
		   #:btrfs-util-strerror

		   #:+btrfs-fs-tree-objectid+
		   #:+btrfs-util-subvolume-iterator-post-order+))

(defpackage #:cl-btrfs
  (:use #:cl)
  (:export #:btrfs-error
           #:btrfs-error-code
           #:btrfs-expect-ok
           #:with-subvolume-iterator
           #:next-subvolume
           #:get-subvolumes)
  (:local-nicknames (:c :cl-btrfs/c-lib)))
