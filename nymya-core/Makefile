# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
include ../version.conf
LIB_NAME ?= nymya
DESCRIPTION ?= NymyaOS Core SDK
PKG_ARCH ?= $(shell uname -m | sed -e 's/x86_64/amd64/g' -e 's/aarch64/arm64/g' -e 's/riscv64/riscv64/g')
KERNEL_MODULE ?= nymya_core.ko
KERNEL_SRC_DIR ?= /lib/modules/$(shell uname -r)/build

# Userland library configuration
LIB_FILE ?= libnymya.so
LIB_HEADERS_DIR ?= nymya

# -----------------------------------------------------------------------------
# Userland targets
# -----------------------------------------------------------------------------
.PHONY: userland
userland:
	@echo "🔨 Building userland SDK for $(PKG_ARCH)"
	@mkdir -p $(LIB_HEADERS_DIR)
	@echo "/* NymyaOS syscall interface */" > $(LIB_HEADERS_DIR)/nymya.h
	@echo "#ifndef NYMYA_H" >> $(LIB_HEADERS_DIR)/nymya.h
	@echo "#define NYMYA_H" >> $(LIB_HEADERS_DIR)/nymya.h
	@echo "" >> $(LIB_HEADERS_DIR)/nymya.h
	@echo "/* Add your userland syscall bindings here */" >> $(LIB_HEADERS_DIR)/nymya.h
	@echo "#endif /* NYMYA_H */" >> $(LIB_HEADERS_DIR)/nymya.h
	@echo "int nymya_syscall_example(int param);" >> $(LIB_HEADERS_DIR)/nymya.h  # Example function declaration
	@gcc -shared -o $(LIB_FILE) -fPIC nymya.c
	@echo "✅ Built $(LIB_FILE)"

# -----------------------------------------------------------------------------
# Kernel module targets
# -----------------------------------------------------------------------------
.PHONY: kernel
kernel:
	@echo "🔨 Building kernel module for $(PKG_ARCH)"
	@mkdir -p kernel_syscalls/$(PKG_ARCH)
	@echo "/* Kernel syscall interface for $(PKG_ARCH) */" > kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "#ifndef NYMYA_KERNEL_H" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "#define NYMYA_KERNEL_H" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "/* Add your kernel syscall definitions here */" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "#endif /* NYMYA_KERNEL_H */" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel.h
	@echo "obj-m := $(KERNEL_MODULE:.ko=).o" > kernel_syscalls/$(PKG_ARCH)/Makefile
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/Makefile
	@echo "$(KERNEL_MODULE:.ko=)-objs := nymya_kernel_module.o" >> kernel_syscalls/$(PKG_ARCH)/Makefile
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/Makefile
	@echo "#include <linux/module.h>" > kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "#include <linux/kernel.h>" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "#include <linux/init.h>" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "#include <linux/fs.h>" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "#include <linux/uaccess.h>" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static int major_number;" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static int device_open(struct inode *, struct file *);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static int device_release(struct inode *, struct file *);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static ssize_t device_read(struct file *, char *, size_t, loff_t *);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static ssize_t device_write(struct file *, const char *, size_t, loff_t *);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static struct file_operations fops = {" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    .open = device_open," >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    .read = device_read," >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    .write = device_write," >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    .release = device_release" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "};" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static int __init nymya_init(void) {" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    major_number = register_chrdev(0, \"nymya\", &fops);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    if (major_number < 0) {" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "        printk(KERN_ALERT \"Nymya: Failed to register major number\\n\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "        return major_number;" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    }" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    printk(KERN_INFO \"Nymya: Registered with major number %d\\n\", major_number);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    return 0;" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "}" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "static void __exit nymya_exit(void) {" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    unregister_chrdev(major_number, \"nymya\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "    printk(KERN_INFO \"Nymya: Unregistered major number %d\\n\", major_number);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "}" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "module_init(nymya_init);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "module_exit(nymya_exit);" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "MODULE_LICENSE(\"GPL\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "MODULE_AUTHOR(\"NymyaOS Team\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "MODULE_DESCRIPTION(\"NymyaOS Core Kernel Module\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "MODULE_VERSION(\"0.1\");" >> kernel_syscalls/$(PKG_ARCH)/nymya_kernel_module.c
	@echo "✅ Built kernel syscall interface for $(PKG_ARCH)"

# -----------------------------------------------------------------------------
# .deb packaging (MUST RUN INSIDE DOCKER)
# -----------------------------------------------------------------------------
.PHONY: deb-all
deb-all: deb-userland deb-kernel

.PHONY: deb-userland
deb-userland:
	@echo "📦 Creating userland .deb for $(PKG_ARCH)"
	@rm -rf nymya-core-userland_$(VERSION)_$(PKG_ARCH)
	@mkdir -p nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN \
		nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/lib \
		nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/include/$(LIB_NAME)
	@cp -f $(LIB_FILE) nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/lib/ || echo "lib file not found, continuing..."
	@mkdir -p nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/include/$(LIB_NAME)/
	@cp -f $(LIB_HEADERS_DIR)/nymya.h nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/include/$(LIB_NAME)/ || echo "header not found, continuing..."
	@echo "Package: nymya-core-userland" > nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Version: $(VERSION)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Architecture: $(PKG_ARCH)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Maintainer: $(MAINTAINER)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Description: $(DESCRIPTION) (Userland Library)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@dpkg-deb --build nymya-core-userland_$(VERSION)_$(PKG_ARCH) .
	@echo "✅ Built nymya-core-userland_$(VERSION)_$(PKG_ARCH).deb"

.PHONY: deb-kernel
deb-kernel:
	@echo "📦 Creating kernel .deb for $(PKG_ARCH)"
	@if [ -f "kernel_syscalls/$(PKG_ARCH)/nymya_core.ko" ]; then \
		ARCH=$(PKG_ARCH) && \
		KERNEL_RELEASE=$$(uname -r) && \
		STAGING_DIR=nymya-core-kernel_$(VERSION)_$$ARCH && \
		rm -rf $$STAGING_DIR && \
		mkdir -p $$STAGING_DIR/DEBIAN && \
		mkdir -p $$STAGING_DIR/lib/modules/$$KERNEL_RELEASE/extra && \
		cp kernel_syscalls/$(PKG_ARCH)/nymya_core.ko $$STAGING_DIR/lib/modules/$$KERNEL_RELEASE/extra/ && \
		echo "Package: nymya-core-kernel" > $$STAGING_DIR/DEBIAN/control && \
		echo "Version: $(VERSION)" >> $$STAGING_DIR/DEBIAN/control && \
		echo "Architecture: $$ARCH" >> $$STAGING_DIR/DEBIAN/control && \
		echo "Maintainer: $(MAINTAINER)" >> $$STAGING_DIR/DEBIAN/control && \
		echo "Depends: linux-image-$$KERNEL_RELEASE" >> $$STAGING_DIR/DEBIAN/control && \
		echo "Description: $(DESCRIPTION) (Kernel Module)" >> $$STAGING_DIR/DEBIAN/control && \
		chmod 644 $$STAGING_DIR/DEBIAN/control && \
		dpkg-deb --build $$STAGING_DIR . && \
		echo "✅ Built $$STAGING_DIR.deb"; \
	else \
		echo "⚠️  Kernel module not found, skipping kernel .deb creation"; \
	fi

# For backward compatibility
.PHONY: deb-userland
deb-userland: userland
	@echo "📦 Creating userland .deb for $(PKG_ARCH)"
	@rm -rf nymya-core-userland_$(VERSION)_$(PKG_ARCH)
	@mkdir -p nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN \
		nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/lib \
		nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/include/$(LIB_NAME)
	@cp -f $(LIB_FILE) nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/lib/
	@cp -f $(LIB_HEADERS_DIR)/nymya.h nymya-core-userland_$(VERSION)_$(PKG_ARCH)/usr/include/$(LIB_NAME)/
	@echo "Package: nymya-core-userland" > nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Version: $(VERSION)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Architecture: $(PKG_ARCH)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Maintainer: $(MAINTAINER)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@echo "Description: $(DESCRIPTION) (Userland Library)" >> nymya-core-userland_$(VERSION)_$(PKG_ARCH)/DEBIAN/control
	@dpkg-deb --build nymya-core-userland_$(VERSION)_$(PKG_ARCH) .
	@echo "✅ Built nymya-core-userland_$(VERSION)_$(PKG_ARCH).deb"
