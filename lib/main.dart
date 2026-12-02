import 'package:flutter/material.dart';

void main() {
  runApp(const MuseuArteApp());
}

class MuseuArteApp extends StatelessWidget {
  const MuseuArteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Museu de Arte',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const ListaObrasPage(),
    );
  }
}

class ObraArte {
  String obra;
  String artista;
  String tecnica;

  ObraArte({
    required this.obra,
    required this.artista,
    required this.tecnica,
  });
}

class ListaObrasPage extends StatefulWidget {
  const ListaObrasPage({super.key});

  @override
  State<ListaObrasPage> createState() => _ListaObrasPageState();
}

class _ListaObrasPageState extends State<ListaObrasPage> {
  // Lista em memória já com o exemplo do enunciado para facilitar testes
  final List<ObraArte> _obras = [
    ObraArte(
      obra: 'Abaporu',
      artista: 'Tarsila',
      tecnica: 'Óleo',
    ),
  ];

  Future<void> _abrirFormulario({ObraArte? obraExistente, int? indice}) async {
    final resultado = await Navigator.push<ObraArte>(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioObraPage(obraExistente: obraExistente),
      ),
    );

    if (resultado != null) {
      setState(() {
        if (indice != null) {
          // Edição: atualiza no mesmo índice sem criar duplicata
          _obras[indice] = resultado;
        } else {
          // Cadastro: adiciona novo registro
          _obras.add(resultado);
        }
      });
    }
  }

  void _removerObra(int indice) {
    setState(() {
      _obras.removeAt(indice);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Museu de Arte'),
      ),
      body: _obras.isEmpty
          ? const Center(
              child: Text('Nenhuma obra cadastrada.'),
            )
          : ListView.builder(
              itemCount: _obras.length,
              itemBuilder: (context, index) {
                final item = _obras[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      item.obra,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Artista: ${item.artista} | Técnica: ${item.tecnica}',
                    ),
                    // Clicar no item abre a tela de edição preenchida
                    onTap: () => _abrirFormulario(obraExistente: item, indice: index),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar',
                          onPressed: () =>
                              _abrirFormulario(obraExistente: item, indice: index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          tooltip: 'Excluir',
                          onPressed: () => _removerObra(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
      ),
    );
  }
}

class FormularioObraPage extends StatefulWidget {
  final ObraArte? obraExistente;

  const FormularioObraPage({super.key, this.obraExistente});

  @override
  State<FormularioObraPage> createState() => _FormularioObraPageState();
}

class _FormularioObraPageState extends State<FormularioObraPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _obraController;
  late final TextEditingController _artistaController;
  late final TextEditingController _tecnicaController;

  @override
  void initState() {
    super.initState();
    _obraController = TextEditingController(text: widget.obraExistente?.obra ?? '');
    _artistaController =
        TextEditingController(text: widget.obraExistente?.artista ?? '');
    _tecnicaController =
        TextEditingController(text: widget.obraExistente?.tecnica ?? '');
  }

  @override
  void dispose() {
    _obraController.dispose();
    _artistaController.dispose();
    _tecnicaController.dispose();
    super.dispose();
  }

  String? _validarCampo(String? valor, String nomeCampo) {
    if (valor == null || valor.trim().isEmpty) {
      return '$nomeCampo é obrigatório e não pode ficar em branco.';
    }
    return null;
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      final obraSalva = ObraArte(
        obra: _obraController.text.trim(),
        artista: _artistaController.text.trim(),
        tecnica: _tecnicaController.text.trim(),
      );
      Navigator.pop(context, obraSalva);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.obraExistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar Obra' : 'Cadastrar Obra'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _obraController,
                decoration: const InputDecoration(
                  labelText: 'Obra',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validarCampo(v, 'Obra'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _artistaController,
                decoration: const InputDecoration(
                  labelText: 'Artista',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validarCampo(v, 'Artista'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tecnicaController,
                decoration: const InputDecoration(
                  labelText: 'Técnica',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validarCampo(v, 'Técnica'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvar,
                  child: Text(editando ? 'Salvar alterações' : 'Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}