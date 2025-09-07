import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/models/loan.dart';

class LoanDetailsScreen extends StatelessWidget {
  final Loan loan;

  const LoanDetailsScreen({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final daysSinceStart = DateTime.now().difference(loan.startDate).inDays;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(loan.projectName),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project info card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información del Proyecto',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    
                    _buildInfoRow(
                      context,
                      Icons.location_on,
                      'Ubicación',
                      loan.projectLocation,
                    ),
                    SizedBox(height: 12.h),
                    
                    _buildInfoRow(
                      context,
                      Icons.calendar_today,
                      'Fecha de Inicio',
                      '${loan.startDate.day}/${loan.startDate.month}/${loan.startDate.year}',
                    ),
                    SizedBox(height: 12.h),
                    
                    _buildInfoRow(
                      context,
                      Icons.access_time,
                      'Duración',
                      '$daysSinceStart días',
                    ),
                    if (loan.notes != null && loan.notes!.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      _buildInfoRow(
                        context,
                        Icons.note,
                        'Notas',
                        loan.notes!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Tools section
            Text(
              'Herramientas Prestadas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    if (loan.items == null || loan.items!.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.build_outlined,
                              size: 48.w,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'No hay herramientas registradas',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: loan.items?.length ?? 0,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = loan.items![index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                              child: Text(
                                item.toolIdentifier.substring(0, 3),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ),
                            title: Text(item.toolName),
                            subtitle: Text('ID: ${item.toolIdentifier}'),
                            trailing: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                'x${item.quantity}',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20.w,
          color: Colors.grey[600],
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
