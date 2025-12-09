#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>
#include <linux/fs.h>
#include <linux/uaccess.h>

static int major_number;

static int device_open(struct inode *, struct file *);
static int device_release(struct inode *, struct file *);
static ssize_t device_read(struct file *, char *, size_t, loff_t *);
static ssize_t device_write(struct file *, const char *, size_t, loff_t *);

static struct file_operations fops = {
    .open = device_open,
    .read = device_read,
    .write = device_write,
    .release = device_release
};

static int __init nymya_init(void) {
    major_number = register_chrdev(0, "nymya", &fops);
    if (major_number < 0) {
        printk(KERN_ALERT "Nymya: Failed to register major number
");
        return major_number;
    }
    printk(KERN_INFO "Nymya: Registered with major number %d
", major_number);
    return 0;
}

static void __exit nymya_exit(void) {
    unregister_chrdev(major_number, "nymya");
    printk(KERN_INFO "Nymya: Unregistered major number %d
", major_number);
}

module_init(nymya_init);
module_exit(nymya_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("NymyaOS Team");
MODULE_DESCRIPTION("NymyaOS Core Kernel Module");
MODULE_VERSION("0.1");
