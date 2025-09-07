import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/loan_provider.dart';
import '../../../../core/models/loan.dart';
import 'loan_card.dart';

class LoanHistoryScreen extends StatefulWidget {
  const LoanHistoryScreen({super.key});

  @override
  State<LoanHistoryScreen> createState() => _LoanHistoryScreenState();
}

class _LoanHistoryScreenState extends State<LoanHistoryScreen> {
  String _selectedFilter = 'all';
  DateTime? _selectedMonth;
  int? _selectedYear;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filters section
        Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              // Status filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', 'Todos'),
                    SizedBox(width: 8.w),
                    _buildFilterChip('completed', 'Completados'),
                    SizedBox(width: 8.w),
                    _buildFilterChip('cancelled', 'Cancelados'),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              
              // Date filters
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectMonth(),
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        _selectedMonth != null
                            ? DateFormat('MMMM yyyy', 'es').format(_selectedMonth!)
                            : 'Seleccionar mes',
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectYear(),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _selectedYear != null
                            ? _selectedYear.toString()
                            : 'Seleccionar año',
                      ),
                    ),
                  ),
                ],
              ),
              
              // Clear filters
              if (_selectedMonth != null || _selectedYear != null || _selectedFilter != 'all')
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedFilter = 'all';
                        _selectedMonth = null;
                        _selectedYear = null;
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Limpiar filtros'),
                  ),
                ),
            ],
          ),
        ),
        
        // History list
        Expanded(
          child: Consumer<LoanProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              List<Loan> filteredLoans = _getFilteredLoans(provider.loans);

              if (filteredLoans.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64.w,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No se encontraron préstamos',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Ajusta los filtros para ver más resultados',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: filteredLoans.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: LoanCard(
                      loan: filteredLoans[index],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == value,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? value : 'all';
        });
      },
    );
  }

  List<Loan> _getFilteredLoans(List<Loan> loans) {
    List<Loan> filtered = loans;

    // Filter by status
    if (_selectedFilter != 'all') {
      filtered = filtered.where((loan) => loan.status == _selectedFilter).toList();
    }

    // Filter by month
    if (_selectedMonth != null) {
      filtered = filtered.where((loan) {
        return loan.startDate.year == _selectedMonth!.year &&
               loan.startDate.month == _selectedMonth!.month;
      }).toList();
    }

    // Filter by year
    if (_selectedYear != null) {
      filtered = filtered.where((loan) {
        return loan.startDate.year == _selectedYear;
      }).toList();
    }

    // Sort by date (newest first)
    filtered.sort((a, b) => b.startDate.compareTo(a.startDate));

    return filtered;
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
        _selectedYear = null; // Clear year filter when month is selected
      });
    }
  }

  Future<void> _selectYear() async {
    final int currentYear = DateTime.now().year;
    final List<int> years = List.generate(10, (index) => currentYear - index);

    final int? selectedYear = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar año'),
        content: SizedBox(
          width: double.minPositive,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: years.length,
            itemBuilder: (context, index) {
              final year = years[index];
              return ListTile(
                title: Text(year.toString()),
                selected: _selectedYear == year,
                onTap: () => Navigator.pop(context, year),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );

    if (selectedYear != null) {
      setState(() {
        _selectedYear = selectedYear;
        _selectedMonth = null; // Clear month filter when year is selected
      });
    }
  }
}
