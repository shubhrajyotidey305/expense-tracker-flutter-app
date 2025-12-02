import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../models/expense.dart';
import '../services/auth_service.dart';
import '../services/expense_service.dart';
import '../services/message_service.dart';
import '../services/sms_bridge.dart';
import '../widgets/app_card.dart';
import '../widgets/expense_tile.dart';
import '../widgets/insight_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ExpenseService _expenseService;
  late final SmsBridge _smsBridge;
  late Future<List<Expense>> _expensesFuture;

  @override
  void initState() {
    super.initState();
    _expenseService = ExpenseService(widget.authService);
    _smsBridge = SmsBridge(MessageService(widget.authService));
    _expensesFuture = _expenseService.fetchExpenses();
    _smsBridge.startListening();
  }

  @override
  void dispose() {
    _smsBridge.dispose();
    super.dispose();
  }

  void _openProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  void _refreshExpenses() {
    setState(() {
      _expensesFuture = _expenseService.fetchExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(onProfileTap: _openProfile),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spending Status',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: CircularPercentIndicator(
                              radius: 70,
                              lineWidth: 12,
                              percent: 0.85,
                              animation: true,
                              animationDuration: 1200,
                              center: Text(
                                '85%',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              progressColor: theme.colorScheme.primary,
                              backgroundColor:
                                  theme.colorScheme.primary.withOpacity(0.12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Insights',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          const InsightItem(
                            index: 1,
                            label: 'Status',
                            value: 'At Risk',
                          ),
                          const InsightItem(
                            index: 2,
                            label: 'Amount limit',
                            value: '10,000 Rs.',
                          ),
                          const InsightItem(
                            index: 3,
                            label: 'Most Spend Category',
                            value: 'Shopping',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Recent Spends',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: _refreshExpenses,
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Expense>>(
                      future: _expensesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: TextStyle(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          );
                        }

                        final expenses = snapshot.data ?? [];
                        if (expenses.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Text('No expenses yet.'),
                          );
                        }

                        return Column(
                          children: expenses
                              .map((expense) => ExpenseTile(expense: expense))
                              .toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onProfileTap});

  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Logo',
          style: theme.textTheme.titleMedium,
        ),
        Text(
          'ExpenseTrackerApp',
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        InkWell(
          onTap: onProfileTap,
          borderRadius: BorderRadius.circular(20),
          child: CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(
              Icons.person,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
