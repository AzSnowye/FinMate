import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_text_field.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditCategoryDialog([CategoryModel? category]) {
    final nameController = TextEditingController(text: category?.name ?? '');
    IconData selectedIcon = category != null
        ? IconData(category.iconCode, fontFamily: 'MaterialIcons')
        : AppIcons.availableIcons.first;
    Color selectedColor = category != null
        ? Color(category.colorValue)
        : AppIcons.availableColors.first;
    String type = category?.type ?? (_tabController.index == 0 ? 'expense' : 'income');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            title: Text(category == null ? 'Tambah Kategori' : 'Edit Kategori'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    controller: nameController,
                    label: 'Nama Kategori',
                    prefixIcon: Icons.category,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Pengeluaran'),
                          selected: type == 'expense',
                          onSelected: (selected) {
                            if (selected) setModalState(() => type = 'expense');
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Pemasukan'),
                          selected: type == 'income',
                          onSelected: (selected) {
                            if (selected) setModalState(() => type = 'income');
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Warna', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppIcons.availableColors.length,
                      itemBuilder: (context, idx) {
                        final color = AppIcons.availableColors[idx];
                        final isSel = color.value == selectedColor.value;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedColor = color),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSel ? Border.all(color: Colors.white, width: 2) : null,
                            ),
                            child: isSel ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Ikon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppIcons.availableIcons.length,
                      itemBuilder: (context, idx) {
                        final icon = AppIcons.availableIcons[idx];
                        final isSel = icon.codePoint == selectedIcon.codePoint;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedIcon = icon),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isSel ? selectedColor.withOpacity(0.2) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: isSel ? Border.all(color: selectedColor, width: 2) : null,
                            ),
                            child: Icon(icon, color: isSel ? selectedColor : Colors.grey, size: 18),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;

                  final provider = Provider.of<FinanceProvider>(context, listen: false);
                  final cat = CategoryModel(
                    id: category?.id,
                    name: name,
                    type: type,
                    iconCode: selectedIcon.codePoint,
                    colorValue: selectedColor.value,
                  );

                  if (category == null) {
                    provider.addCategory(cat);
                  } else {
                    provider.updateCategory(cat);
                  }

                  Navigator.of(ctx).pop();
                },
                child: const Text('Simpan', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primaryDark,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, finance, child) {
          final expenseCategories = finance.categories.where((c) => c.type == 'expense').toList();
          final incomeCategories = finance.categories.where((c) => c.type == 'income').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCategoryList(expenseCategories),
              _buildCategoryList(incomeCategories),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddEditCategoryDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryList(List<CategoryModel> categories) {
    if (categories.isEmpty) {
      return const Center(child: Text('Belum ada kategori.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(cat.colorValue).withOpacity(0.15),
              child: Icon(
                IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
                color: Color(cat.colorValue),
                size: 20,
              ),
            ),
            title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () => _showAddEditCategoryDialog(cat),
                ),
                if (!cat.isDefault)
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.danger, size: 18),
                    onPressed: () {
                      Provider.of<FinanceProvider>(context, listen: false).deleteCategory(cat.id!);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
