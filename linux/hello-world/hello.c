#include <linux/init.h>
#include <linux/module.h>	
#include <linux/kernel.h>	


static int __init init_function(void)
{
	printk("Hello, world\n");
	return 0;
}

static void __exit cleanup_function(void)
{
	printk("Goodbye, cruel world\n");
}

module_init(init_function);
module_exit(cleanup_function);
MODULE_AUTHOR("Noah Tegeder");
MODULE_DESCRIPTION("HELLO WORLD");
MODULE_VERSION("v1.0");
MODULE_LICENSE("Dual MIT/GPL");