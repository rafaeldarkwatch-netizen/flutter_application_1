import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/pos_state.dart';
import 'admin.dart';
import 'categories.dart';
import 'ingredients_addons.dart';

class MainAdminScreen extends StatefulWidget {
  const MainAdminScreen({super.key});

  @override
  State<MainAdminScreen> createState() => _MainAdminScreenState();
}

class _MainAdminScreenState extends State<MainAdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'HC Hamburgueria - Administração',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'exit_and_sync') {
                _exitAndSync(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'exit_and_sync',
                child: Row(
                  children: [
                    const Icon(Icons.exit_to_app, color: Colors.red),
                    const SizedBox(width: 8),
                    const Text(
                      'Sair',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white70,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(
              icon: Icon(Icons.fastfood),
              text: 'Produtos',
            ),
            Tab(
              icon: Icon(Icons.category),
              text: 'Categorias',
            ),
            Tab(
              icon: Icon(Icons.add_circle_outline),
              text: 'Adicionais',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          AdminScreen(),
          CategoriesScreen(),
          IngredientsAddOnsScreen(),
        ],
      ),
    );
  }

  Future<void> _exitAndSync(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fechando aplicativo...'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      
      // Pequeno delay para mostrar a mensagem
      await Future.delayed(const Duration(seconds: 2));
      
      // Fechar o aplicativo
      if (!context.mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      exit(0);
      
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao fechar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
