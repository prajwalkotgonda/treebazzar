import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SearchableDropdownField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final List<String> options;
  final String? Function(String?)? validator;
  final void Function(String)? onSelected;
  final bool allowManualInput;

  const SearchableDropdownField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.options,
    this.validator,
    this.onSelected,
    this.allowManualInput = false,
  });

  @override
  State<SearchableDropdownField> createState() =>
      _SearchableDropdownFieldState();
}

class _SearchableDropdownFieldState extends State<SearchableDropdownField> {
  void _showOptionsBottomSheet(BuildContext context) {
    final searchCtrl = TextEditingController();
    List<String> currentList = List.from(widget.options);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomPadding = MediaQuery.of(ctx).viewInsets.bottom;
            return Container(
              height: MediaQuery.of(ctx).size.height * 0.72 + (bottomPadding > 0 ? 40 : 0),
              padding: EdgeInsets.only(bottom: bottomPadding),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // Handle pill
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(widget.icon, size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              widget.label.replaceAll("*", "").trim(),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Search inside sheet
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F4EE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E7DE)),
                      ),
                      child: TextField(
                        controller: searchCtrl,
                        autofocus: false,
                        style: const TextStyle(fontSize: 14),
                        onChanged: (query) {
                          setModalState(() {
                            final q = query.trim().toLowerCase();
                            if (q.isEmpty) {
                              currentList = List.from(widget.options);
                            } else {
                              currentList = widget.options
                                  .where((item) =>
                                      item.toLowerCase().contains(q))
                                  .toList();
                            }
                          });
                        },
                        decoration: InputDecoration(
                          hintText: "शोधा किंवा निवडा...",
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 19,
                            color: Color(0xFF2E7D32),
                          ),
                          suffixIcon: searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    searchCtrl.clear();
                                    setModalState(() {
                                      currentList = List.from(widget.options);
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),

                  // Sub-header count
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          "एकूण ${currentList.length} पर्याय",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),

                  // Options list
                  Expanded(
                    child: currentList.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_off_rounded,
                                    size: 40,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "सापडले नाही. तुम्ही थेट टाईप करू शकता.",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  if (searchCtrl.text.trim().isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        widget.controller.text =
                                            searchCtrl.text.trim();
                                        widget.onSelected
                                            ?.call(searchCtrl.text.trim());
                                        setState(() {});
                                        Navigator.of(ctx).pop();
                                      },
                                      child: Text(
                                          "\"${searchCtrl.text.trim()}\" वापरा"),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: currentList.length,
                            separatorBuilder: (ctx, idx) =>
                                const Divider(height: 1, indent: 56),
                            itemBuilder: (ctx, idx) {
                              final item = currentList[idx];
                              final isSelected =
                                  widget.controller.text.trim() == item;

                              return ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFE8F5E9)
                                        : const Color(0xFFF1F4EE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    widget.icon,
                                    size: 18,
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                title: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textDark,
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.primary,
                                        size: 22,
                                      )
                                    : const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                onTap: () {
                                  widget.controller.text = item;
                                  widget.onSelected?.call(item);
                                  setState(() {});
                                  Navigator.of(ctx).pop();
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.controller.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B432A),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _showOptionsBottomSheet(context),
          borderRadius: BorderRadius.circular(14),
          child: IgnorePointer(
            ignoring: !widget.allowManualInput,
            child: TextFormField(
              controller: widget.controller,
              readOnly: !widget.allowManualInput,
              validator: widget.validator,
              onTap: widget.allowManualInput ? null : () => _showOptionsBottomSheet(context),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B432A),
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.normal,
                  color: Colors.grey.shade400,
                ),
                prefixIcon: Icon(
                  widget.icon,
                  color: hasValue ? AppColors.primary : Colors.grey.shade600,
                  size: 20,
                ),
                suffixIcon: Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                filled: true,
                fillColor: hasValue ? const Color(0xFFF9FCF8) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E7DE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: hasValue ? const Color(0xFF81C784) : const Color(0xFFE2E7DE),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF1E5631),
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
