import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';

class ResidentsManagerPage extends StatefulWidget {
  const ResidentsManagerPage({super.key});

  @override
  State<ResidentsManagerPage> createState() => _ResidentsManagerPageState();
}

class _ResidentsManagerPageState extends State<ResidentsManagerPage> {
  final SupabaseClient _supabase = Supabase.instance.client;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _roomNumberController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _facultyController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final List<Map<String, String>> _permissionItems = const [
    {'value': 'resident', 'label': 'Проживающий'},
    {'value': 'admin', 'label': 'Администратор'},
    {'value': 'commandant', 'label': 'Комендант'},
    {'value': 'floor_head', 'label': 'Староста этажа'},
  ];

  List<Map<String, dynamic>> _residents = [];
  List<Map<String, dynamic>> _filteredResidents = [];

  Map<String, dynamic>? _selectedResident;

  bool _isLoading = true;
  bool _isAdding = false;
  bool _isEditing = false;

  String _permissions = 'resident';
  String _currentPassword = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterResidents);
    _loadResidents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fullNameController.dispose();
    _roomNumberController.dispose();
    _phoneController.dispose();
    _facultyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isReadOnly => !_isAdding && !_isEditing;

  String _normalizePermission(dynamic permission) {
    final value = (permission ?? '').toString().trim();

    final exists = _permissionItems.any((item) => item['value'] == value);
    if (exists) return value;

    return 'resident';
  }

  String _permissionLabel(String permission) {
    for (final item in _permissionItems) {
      if (item['value'] == permission) {
        return item['label']!;
      }
    }
    return 'Проживающий';
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Future<void> _loadResidents() async {
    setState(() => _isLoading = true);

    try {
      final response = await _supabase
          .from('resident')
          .select('*')
          .order('resident_id', ascending: false);

      final residents = List<Map<String, dynamic>>.from(response);

      setState(() {
        _residents = residents;
        _filteredResidents = List<Map<String, dynamic>>.from(residents);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки данных: $e')),
      );
    }
  }

  void _filterResidents() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredResidents = List<Map<String, dynamic>>.from(_residents);
      } else {
        _filteredResidents = _residents.where((resident) {
          final fullName = (resident['full_name'] ?? '').toString().toLowerCase();
          final room = (resident['room_number'] ?? '').toString().toLowerCase();
          return fullName.contains(query) || room.contains(query);
        }).toList();
      }
    });
  }

  void _clearForm() {
    _fullNameController.clear();
    _roomNumberController.clear();
    _phoneController.clear();
    _facultyController.clear();
    _usernameController.clear();
    _passwordController.clear();
    _permissions = 'resident';
    _currentPassword = '';
  }

  void _startAddingResident() {
    _clearForm();

    setState(() {
      _isAdding = true;
      _isEditing = false;
      _selectedResident = null;
    });

    _showResidentForm();
  }

  Future<void> _selectResident(Map<String, dynamic> resident) async {
    final userViewModel = context.read<UserViewModel>();
    await userViewModel.getUserByResidentId(resident['resident_id'] as int);

    _fullNameController.text = (resident['full_name'] ?? '').toString();
    _roomNumberController.text = (resident['room_number'] ?? '').toString();
    _phoneController.text = (resident['phone'] ?? '').toString();
    _facultyController.text = (resident['faculty'] ?? '').toString();
    _passwordController.clear();

    if (userViewModel.currentUser != null) {
      _usernameController.text = userViewModel.currentUser!.username;
      _currentPassword = userViewModel.currentUser!.password;
      _permissions = _normalizePermission(userViewModel.currentUser!.permissions);
    } else {
      _usernameController.clear();
      _currentPassword = '';
      _permissions = 'resident';
    }

    setState(() {
      _selectedResident = resident;
      _isAdding = false;
      _isEditing = false;
    });

    _showResidentForm();
  }

  void _startEditingFromModal(StateSetter modalSetState) {
    setState(() {
      _isEditing = true;
      _isAdding = false;
    });

    modalSetState(() {});
  }

  Future<void> _showResidentForm() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            final currentPermission = _normalizePermission(_permissions);

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _isAdding
                              ? 'Добавление проживающего'
                              : _isEditing
                                  ? 'Редактирование проживающего'
                                  : 'Информация о проживающем',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isAdding
                              ? 'Заполните данные нового пользователя'
                              : _isEditing
                                  ? 'Измените нужные поля и сохраните'
                                  : 'Просмотр данных выбранного проживающего',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 20),

                        TextField(
                          controller: _fullNameController,
                          readOnly: _isReadOnly,
                          decoration: _inputDecoration('ФИО'),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _roomNumberController,
                          readOnly: _isReadOnly,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration('Номер комнаты'),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _phoneController,
                          readOnly: _isReadOnly,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration('Телефон'),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _facultyController,
                          readOnly: _isReadOnly,
                          decoration: _inputDecoration('Факультет'),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: _usernameController,
                          readOnly: !_isAdding,
                          decoration: _inputDecoration('Логин'),
                        ),
                        const SizedBox(height: 14),

                        if (_isAdding || _isEditing)
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: _inputDecoration(
                              _isAdding ? 'Пароль' : 'Новый пароль',
                            ).copyWith(
                              hintText: _isEditing
                                  ? 'Оставьте пустым, если менять не нужно'
                                  : null,
                            ),
                          )
                        else
                          TextField(
                            readOnly: true,
                            decoration: _inputDecoration('Пароль').copyWith(
                              hintText: _currentPassword.isNotEmpty
                                  ? '••••••••'
                                  : 'Нет пароля',
                            ),
                          ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: currentPermission,
                          decoration: _inputDecoration('Роль пользователя'),
                          items: _permissionItems
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item['value'],
                                  child: Text(item['label']!),
                                ),
                              )
                              .toList(),
                          onChanged: _isReadOnly
                              ? null
                              : (value) {
                                  if (value == null) return;

                                  modalSetState(() {
                                    _permissions = value;
                                  });

                                  setState(() {
                                    _permissions = value;
                                  });
                                },
                        ),

                        if (_isReadOnly) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Текущая роль: ${_permissionLabel(currentPermission)}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ],

                        const SizedBox(height: 22),

                        if (!_isAdding && !_isEditing && _selectedResident != null)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _startEditingFromModal(modalSetState),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Редактировать'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                        if (_isAdding || _isEditing) ...[
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isAdding ? _addResident : _updateResident,
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(52),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: Text(
                                    _isAdding ? 'Добавить проживающего' : 'Сохранить изменения',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(bottomSheetContext),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text('Закрыть'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addResident() async {
    if (_fullNameController.text.trim().isEmpty ||
        _roomNumberController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните обязательные поля')),
      );
      return;
    }

    try {
      final existingUser = await _supabase
          .from('user')
          .select('username')
          .eq('username', _usernameController.text.trim())
          .maybeSingle();

      if (existingUser != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Пользователь с таким логином уже существует'),
          ),
        );
        return;
      }

      final maxIdResponse = await _supabase
          .from('resident')
          .select('resident_id')
          .order('resident_id', ascending: false)
          .limit(1)
          .maybeSingle();

      final int newResidentId = maxIdResponse == null
          ? 1
          : (maxIdResponse['resident_id'] as int) + 1;

      await _supabase.from('resident').insert({
        'resident_id': newResidentId,
        'full_name': _fullNameController.text.trim(),
        'room_number': _roomNumberController.text.trim(),
        'phone': _phoneController.text.trim(),
        'faculty': _facultyController.text.trim(),
      });

      final userViewModel = context.read<UserViewModel>();
      await userViewModel.createUser(
        residentId: newResidentId,
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        permissions: _normalizePermission(_permissions),
      );

      await _loadResidents();

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Проживающий успешно добавлен')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при добавлении: $e')),
      );
    }
  }

  Future<void> _updateResident() async {
    if (_selectedResident == null) return;

    try {
      await _supabase.from('resident').update({
        'full_name': _fullNameController.text.trim(),
        'room_number': _roomNumberController.text.trim(),
        'phone': _phoneController.text.trim(),
        'faculty': _facultyController.text.trim(),
      }).eq('resident_id', _selectedResident!['resident_id']);

      final userViewModel = context.read<UserViewModel>();
      await userViewModel.updateUser(
        residentId: _selectedResident!['resident_id'] as int,
        newPassword: _passwordController.text.trim().isEmpty
            ? null
            : _passwordController.text.trim(),
        newPermissions: _normalizePermission(_permissions),
      );

      await _loadResidents();

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Данные успешно обновлены')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при обновлении: $e')),
      );
    }
  }

  Widget _buildResidentCard(Map<String, dynamic> resident) {
    final isSelected =
        _selectedResident?['resident_id'] == resident['resident_id'];

    return Card(
      elevation: isSelected ? 3 : 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          child: Text(
            ((resident['full_name'] ?? '').toString().isNotEmpty)
                ? (resident['full_name'] as String).trim()[0].toUpperCase()
                : '?',
          ),
        ),
        title: Text(
          (resident['full_name'] ?? '').toString(),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('Комната: ${(resident['room_number'] ?? '').toString()}'),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _selectResident(resident),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление проживающими'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _startAddingResident,
            icon: const Icon(Icons.person_add_alt_1),
            tooltip: 'Добавить проживающего',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Поиск по ФИО или комнате',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredResidents.isEmpty
                    ? const Center(
                        child: Text(
                          'Нет данных для отображения',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadResidents,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _filteredResidents.length,
                          itemBuilder: (context, index) {
                            return _buildResidentCard(_filteredResidents[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}