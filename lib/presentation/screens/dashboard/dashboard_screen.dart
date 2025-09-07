import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/inventory_provider.dart';
import '../../../core/providers/loan_provider.dart';
import '../../../core/utils/responsive_helper.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            Card(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2,
                      size: 48.w,
                      color: Theme.of(context).primaryColor,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bienvenido al Sistema SIME',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Gestión de Inventario de Herramientas',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Statistics cards
            Consumer2<InventoryProvider, LoanProvider>(
              builder: (context, inventory, loans, _) {
                final totalTools = inventory.tools.fold<int>(0, (sum, tool) => sum + tool.quantity);
                final availableTools = inventory.tools.fold<int>(0, (sum, tool) => sum + tool.availableQuantity);
                final activeLoans = loans.loans.where((loan) => loan.status == 'active').length;
                final totalCategories = inventory.categories.length;

                return ResponsiveHelper.buildResponsiveGrid(
                  context: context,
                  children: [
                        _StatCard(
                          title: 'Total Herramientas',
                          value: totalTools.toString(),
                          icon: Icons.build,
                          color: Colors.blue,
                        ),
                        _StatCard(
                          title: 'Disponibles',
                          value: availableTools.toString(),
                          icon: Icons.check_circle,
                          color: Colors.green,
                        ),
                        _StatCard(
                          title: 'Préstamos Activos',
                          value: activeLoans.toString(),
                          icon: Icons.assignment,
                          color: Colors.orange,
                        ),
                        _StatCard(
                          title: 'Categorías',
                          value: totalCategories.toString(),
                          icon: Icons.category,
                          color: Colors.purple,
                        ),
                      ],
                );
              },
            ),
            SizedBox(height: 24.h),

            // Recent activity section
            Text(
              'Actividad Reciente',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            
            Consumer<LoanProvider>(
              builder: (context, loanProvider, _) {
                final recentLoans = loanProvider.loans.take(5).toList();
                
                if (recentLoans.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(32.w),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.assignment_outlined,
                              size: 48.w,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'No hay préstamos registrados',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                
                return Card(
                  child: Column(
                    children: recentLoans.map((loan) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: loan.status == 'active' 
                              ? Colors.green.shade100 
                              : Colors.grey.shade100,
                          child: Icon(
                            loan.status == 'active' 
                                ? Icons.assignment_turned_in 
                                : Icons.assignment_late,
                            color: loan.status == 'active' 
                                ? Colors.green 
                                : Colors.grey,
                          ),
                        ),
                        title: Text(loan.projectName),
                        subtitle: Text(loan.projectLocation),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              loan.status == 'active' ? 'Activo' : 'Finalizado',
                              style: TextStyle(
                                color: loan.status == 'active' 
                                    ? Colors.green 
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${loan.startDate.day}/${loan.startDate.month}/${loan.startDate.year}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Icon(
                icon,
                size: 32.w,
                color: color,
              ),
            ),
            SizedBox(height: 8.h),
            Flexible(
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 4.h),
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
