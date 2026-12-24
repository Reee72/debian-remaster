// SPDX-License-Identifier: GPL-2.0
// CyberDragon OS - modul kernel bertema (Loadable Kernel Module)
// Memuat banner naga ke log kernel (dmesg) dan menyediakan /proc/cyberdragon.
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/utsname.h>

#define CD_PROC    "cyberdragon"
#define CD_VERSION "1.0.0"

static char *mode = "guardian";
module_param(mode, charp, 0444);
MODULE_PARM_DESC(mode, "Mode naga CyberDragon (default: guardian)");

static int cd_show(struct seq_file *m, void *v)
{
	seq_puts(m,
		"===============================================\n"
		"        CyberDragon OS - Kernel Module\n"
		"===============================================\n"
		"              __        __\n"
		"             /  \\.----./  \\\n"
		"             \\    (oo)    /     >=< CyberDragon\n"
		"              \\__/`--'\\__/\n"
		"\n");
	seq_printf(m, "  Author  : Reee72\n");
	seq_printf(m, "  Version : %s\n", CD_VERSION);
	seq_printf(m, "  Mode    : %s\n", mode);
	seq_printf(m, "  Kernel  : %s\n", init_utsname()->release);
	seq_puts(m,   "  Status  : naga menjaga kernel ini.\n");
	return 0;
}

static int cd_open(struct inode *inode, struct file *file)
{
	return single_open(file, cd_show, NULL);
}

static const struct proc_ops cd_proc_ops = {
	.proc_open    = cd_open,
	.proc_read    = seq_read,
	.proc_lseek   = seq_lseek,
	.proc_release = single_release,
};

static struct proc_dir_entry *cd_entry;

static int __init cd_init(void)
{
	cd_entry = proc_create(CD_PROC, 0444, NULL, &cd_proc_ops);
	if (!cd_entry)
		return -ENOMEM;
	pr_info("CyberDragon: modul kernel dimuat (mode=%s) - /proc/%s siap. RAWR!\n",
		mode, CD_PROC);
	return 0;
}

static void __exit cd_exit(void)
{
	proc_remove(cd_entry);
	pr_info("CyberDragon: modul kernel dilepas. Naga kembali tidur.\n");
}

module_init(cd_init);
module_exit(cd_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Reee72");
MODULE_DESCRIPTION("CyberDragon OS - modul kernel bertema (banner + /proc/cyberdragon)");
MODULE_VERSION(CD_VERSION);
