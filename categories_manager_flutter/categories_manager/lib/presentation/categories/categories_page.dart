import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/category.dart';
import '../auth/auth_controller.dart';
import 'category_controller.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<CategoryController>();
    return Scaffold(appBar: AppBar(title: const Text('إدارة الأقسام'), actions: [IconButton(tooltip: 'تسجيل الخروج', onPressed: () => Get.find<AuthController>().logout(), icon: const Icon(Icons.logout))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _edit(context, c), icon: const Icon(Icons.add), label: const Text('قسم جديد')),
      body: Obx(() {
        if (c.loading.value && c.categories.isEmpty) return const Center(child: CircularProgressIndicator());
        if (c.error.value.isNotEmpty && c.categories.isEmpty) return _StateView(icon: Icons.cloud_off, title: 'تعذر تحميل الأقسام', detail: c.error.value, action: c.fetchCategories);
        return RefreshIndicator(onRefresh: c.fetchCategories, child: c.categories.isEmpty
          ? ListView(children: [SizedBox(height: MediaQuery.of(context).size.height * .28), const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey), const Center(child: Text('لا توجد أقسام حتى الآن')), const Center(child: Text('اسحب للأسفل للتحديث'))])
          : ListView.separated(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), itemCount: c.categories.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (_, i) => _CategoryTile(category: c.categories[i], onEdit: () => _edit(context, c, c.categories[i]), onDelete: () => _confirmDelete(context, c, c.categories[i]))));
      }));
  }
  Future<void> _edit(BuildContext context, CategoryController c, [Category? item]) async {
    final controller = TextEditingController(text: item?.name ?? '');
    await Get.dialog(AlertDialog(title: Text(item == null ? 'إضافة قسم' : 'تعديل القسم'), content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'اسم القسم')), actions: [TextButton(onPressed: Get.back, child: const Text('إلغاء')), Obx(() => FilledButton(onPressed: c.saving.value ? null : () async { final name = controller.text.trim(); if (name.isEmpty) return; final ok = await c.save(id: item?.id, name: name); if (ok) Get.back(); }, child: c.saving.value ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('حفظ')))]));
    controller.dispose();
  }
  Future<void> _confirmDelete(BuildContext context, CategoryController c, Category item) async {
    final yes = await Get.dialog<bool>(AlertDialog(title: const Text('حذف القسم'), content: Text('هل تريد حذف «${item.name}»؟'), actions: [TextButton(onPressed: () => Get.back(result: false), child: const Text('إلغاء')), FilledButton.tonal(onPressed: () => Get.back(result: true), child: const Text('حذف'))]));
    if (yes == true) { await c.remove(item.id); if (c.error.value.isNotEmpty) Get.snackbar('تعذر الحذف', c.error.value); }
  }
}
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onEdit, required this.onDelete});
  final Category category; final VoidCallback onEdit, onDelete;
  @override Widget build(BuildContext context) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.folder_outlined)), title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text('المعرّف: ${category.id ?? '-'}'), trailing: PopupMenuButton<String>(onSelected: (v) => v == 'edit' ? onEdit() : onDelete(), itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('تعديل')), PopupMenuItem(value: 'delete', child: Text('حذف'))])));
}
class _StateView extends StatelessWidget {
  const _StateView({required this.icon, required this.title, required this.detail, required this.action});
  final IconData icon; final String title, detail; final VoidCallback action;
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 56, color: Colors.grey), const SizedBox(height: 12), Text(title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), Text(detail, textAlign: TextAlign.center), const SizedBox(height: 16), FilledButton.icon(onPressed: action, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة'))])));
}
