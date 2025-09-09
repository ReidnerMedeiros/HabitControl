import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HabitController()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: HabitApp(),
    ),
  );
}

// Modelo de hábito
class Habit {
  String id;
  String name;
  bool completed;

  Habit({required this.id, required this.name, this.completed = false});
}

// Controller de hábitos
class HabitController extends ChangeNotifier {
  List<Habit> habits = [];

  void addHabit(String name) {
    habits.add(Habit(id: Uuid().v4(), name: name));
    notifyListeners();
  }

  void toggleHabit(String id) {
    final habit = habits.firstWhere((h) => h.id == id);
    habit.completed = !habit.completed;
    notifyListeners();
  }

  int get completedCount => habits.where((h) => h.completed).length;
  int get totalCount => habits.length;
}

// Controller de tema
class ThemeController extends ChangeNotifier {
  bool isDark = false;

  ThemeMode get currentTheme => isDark ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    isDark = !isDark;
    notifyListeners();
  }
}

// Rotas
class Routes {
  static const home = '/';
  static const createHabit = '/create';
  static const habitDetails = '/details';
}

// App principal
class HabitApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);

    return MaterialApp(
      title: 'Controle de Hábitos',
      theme: ThemeData(primarySwatch: Colors.green),
      darkTheme: ThemeData.dark(),
      themeMode: themeController.currentTheme,
      initialRoute: Routes.home,
      routes: {
        Routes.home: (_) => HomePage(),
        Routes.createHabit: (_) => CreateHabitPage(),
        Routes.habitDetails: (_) => HabitDetailsPage(),
      },
    );
  }
}

// Tela Home com TabBar e estatísticas
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context);

    return DefaultTabController(
      length: 4, // agora temos 4 abas
      child: Scaffold(
        appBar: AppBar(
          title: Text('Meus Hábitos'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Todos'),
              Tab(text: 'Concluídos'),
              Tab(text: 'Estatísticas'),
              Tab(text: 'Configurações'), // nova aba
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Aba "Todos"
            ListView.builder(
              itemCount: controller.habits.length,
              itemBuilder: (_, index) {
                final habit = controller.habits[index];
                return ListTile(
                  title: Text(habit.name),
                  leading: Checkbox(
                    value: habit.completed,
                    onChanged: (_) => controller.toggleHabit(habit.id),
                  ),
                  onTap: () => Navigator.pushNamed(
                      context, Routes.habitDetails,
                      arguments: habit),
                );
              },
            ),
            // Aba "Concluídos"
            ListView(
              children: controller.habits
                  .where((h) => h.completed)
                  .map((habit) => ListTile(
                        title: Text(habit.name),
                        leading: Checkbox(
                          value: habit.completed,
                          onChanged: (_) => controller.toggleHabit(habit.id),
                        ),
                        onTap: () => Navigator.pushNamed(
                            context, Routes.habitDetails,
                            arguments: habit),
                      ))
                  .toList(),
            ),
            // Aba "Estatísticas"
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _StatCard(
                    title: 'Total de hábitos',
                    value: controller.totalCount.toString(),
                    color: Colors.blue,
                  ),
                  _StatCard(
                    title: 'Hábitos concluídos',
                    value: controller.completedCount.toString(),
                    color: Colors.green,
                  ),
                  _StatCard(
                    title: 'Hábitos pendentes',
                    value:
                        (controller.totalCount - controller.completedCount)
                            .toString(),
                    color: Colors.red,
                  ),
                ],
              ),
            ),
            // Aba "Configurações"
            SettingsPage(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, Routes.createHabit),
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}

// Card de estatística
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard(
      {required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.2),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text(value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// Tela Criar Hábito
class CreateHabitPage extends StatefulWidget {
  @override
  _CreateHabitPageState createState() => _CreateHabitPageState();
}

class _CreateHabitPageState extends State<CreateHabitPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text('Criar Hábito')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Nome do hábito'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Digite um nome';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                child: Text('Adicionar'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    controller.addHabit(_nameController.text);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tela de Detalhes do Hábito
class HabitDetailsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final habit = ModalRoute.of(context)!.settings.arguments as Habit;

    return Scaffold(
      appBar: AppBar(title: Text('Detalhes do Hábito')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Nome: ${habit.name}', style: TextStyle(fontSize: 24)),
            Text('Completo: ${habit.completed ? "Sim" : "Não"}',
                style: TextStyle(fontSize: 24)),
          ],
        ),
      ),
    );
  }
}

// Tela de Configurações
class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Configurações', style: TextStyle(fontSize: 24)),
          SizedBox(height: 20),
          ElevatedButton.icon(
            icon: Icon(Icons.brightness_6),
            label: Text('Alterar Tema'),
            onPressed: () => themeController.toggleTheme(),
          ),
        ],
      ),
    );
  }
}
