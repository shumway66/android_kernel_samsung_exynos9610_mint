// SPDX-License-Identifier: GPL-2.0
/*
 * Ultimate Kernel A50: /sys/class/dp_sec/dex
 *
 * One UI 9's launcher opens the wireless DeX window from the quick panel
 * button only if this file exists. Samsung's DisplayPort driver creates it on
 * phones with video output over USB-C. The A50 has no such output, but wireless
 * DeX does not need it. The file always reads 0: no DisplayPort DeX session.
 */
#include <linux/device.h>
#include <linux/err.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include <linux/module.h>

static ssize_t dex_show(struct class *class, struct class_attribute *attr,
			char *buf)
{
	return scnprintf(buf, PAGE_SIZE, "0\n");
}
static CLASS_ATTR_RO(dex);

static int __init ur_dex_class_init(void)
{
	struct class *dp_class = class_create(THIS_MODULE, "dp_sec");
	int ret;

	if (IS_ERR(dp_class))
		return PTR_ERR(dp_class);

	ret = class_create_file(dp_class, &class_attr_dex);
	if (ret)
		class_destroy(dp_class);
	return ret;
}
late_initcall(ur_dex_class_init);
