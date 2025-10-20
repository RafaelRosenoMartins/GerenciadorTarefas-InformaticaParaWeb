import 'dart:io';

// -----------------------------------------------------------------------------
// 1. CLASSE TAREFA
// -----------------------------------------------------------------------------

// Rafael Roseno Martins
// 3º Semestre de Informática para Web
// 2º Semetre de Ciência da Computação

class Tarefa {
  // Atributos
  int id;
  String titulo;
  String? descricao; 
  bool finalizada;


  Tarefa(this.id, this.titulo, {this.descricao, this.finalizada = false});

  
  @override
  String toString() {
    final status = finalizada ? '[FEITO]' : '[PENDENTE]';
    final desc = descricao != null && descricao!.isNotEmpty ? ' - Desc: $descricao' : '';
    return '$status ID: $id - Título: $titulo$desc';
  }


  String toDetalhes() {
    final status = finalizada ? 'Sim' : 'Não';
    return 'ID: $id\n'
           'Título: $titulo\n'
           'Descrição: ${descricao ?? 'Nenhuma'}\n'
           'Finalizada: $status';
  }
}


class GerenciadorDeTarefas {
  final List<Tarefa> _tarefas = [];
  int _proximoId = 1;

  
  void criarTarefa(String titulo, [String? descricao]) {
    final novaTarefa = Tarefa(_proximoId++, titulo, descricao: descricao);
    _tarefas.add(novaTarefa);
    print('\n✅ Tarefa criada com sucesso! (ID: ${novaTarefa.id})');
  }

 
  List<Tarefa> listarTarefas() {
    return _tarefas;
  }


  Tarefa? _buscarTarefa(int id) {
    try {
      return _tarefas.firstWhere((t) => t.id == id);
    } catch (e) {
      return null; 
    }
  }

 
  bool editarTarefa(int id, String novoTitulo, String? novaDescricao) {
    final tarefa = _buscarTarefa(id);
    if (tarefa != null) {
      tarefa.titulo = novoTitulo;
      tarefa.descricao = novaDescricao;
      return true;
    }
    return false;
  }


  bool marcarFinalizada(int id, bool finalizada) {
    final tarefa = _buscarTarefa(id);
    if (tarefa != null) {
      tarefa.finalizada = finalizada;
      return true;
    }
    return false;
  }


  bool excluirTarefa(int id) {
    return _tarefas.removeWhere((t) => t.id == id) > 0;
  }
}


class AppCLI {
  final GerenciadorDeTarefas _gerenciador = GerenciadorDeTarefas();
  
 
  void _exibirMenu() {
    print('\n--- Gerenciador de Tarefas ---');
    print('1. Criar nova tarefa');
    print('2. Listar tarefas');
    print('3. Editar tarefa');
    print('4. Marcar/Desmarcar como finalizada');
    print('5. Excluir tarefa');
    print('0. Sair');
    stdout.write('Escolha uma opção: ');
  }

  
  String _lerEntrada() => stdin.readLineSync() ?? '';


  int? _lerId(String mensagem) {
    stdout.write(mensagem);
    final idString = _lerEntrada();
    return int.tryParse(idString);
  }

  // Implementa a funcionalidade de criação
  void _criarNovaTarefa() {
    stdout.write('Título da tarefa: ');
    final titulo = _lerEntrada();

    if (titulo.isEmpty) {
      print(' Título não pode ser vazio.');
      return;
    }

    stdout.write('Descrição (opcional, ENTER para pular): ');
    final descricao = _lerEntrada();

    _gerenciador.criarTarefa(titulo, descricao);
  }

  // Implementa a funcionalidade de listagem
  void _listarTarefas() {
    final tarefas = _gerenciador.listarTarefas();
    if (tarefas.isEmpty) {
      print('\nNenhuma tarefa cadastrada.');
      return;
    }

    print('\n--- LISTA DE TAREFAS (${tarefas.length}) ---');
    for (var tarefa in tarefas) {
      print(tarefa);
    }
  }

  // Implementa a funcionalidade de edição
  void _editarTarefa() {
    _listarTarefas();
    final id = _lerId('Digite o ID da tarefa para editar: ');
    if (id == null) {
      print(' ID inválido.');
      return;
    }

    final tarefaAntiga = _gerenciador._buscarTarefa(id);
    if (tarefaAntiga == null) {
      print(' Tarefa com ID $id não encontrada.');
      return;
    }

    print('\n--- Editando Tarefa ${tarefaAntiga.id} ---');
    print(tarefaAntiga.toDetalhes());
    
    stdout.write('Novo Título (ENTER para manter "${tarefaAntiga.titulo}"): ');
    final novoTitulo = _lerEntrada();
    
    stdout.write('Nova Descrição (ENTER para manter): ');
    final novaDescricao = _lerEntrada();
    
    // Usa o novo título ou mantém o antigo
    final tituloFinal = novoTitulo.isEmpty ? tarefaAntiga.titulo : novoTitulo;
    
    // Usa a nova descrição, 'null' se vazia, ou mantém a antiga
    String? descricaoFinal;
    if (novaDescricao.isEmpty) {
        descricaoFinal = tarefaAntiga.descricao;
    } else {
        descricaoFinal = novaDescricao;
    }

    if (_gerenciador.editarTarefa(id, tituloFinal, descricaoFinal)) {
      print('\n Tarefa $id editada com sucesso!');
    } else {
      print(' Erro ao editar a tarefa.');
    }
  }

  // Implementa a funcionalidade de marcar/desmarcar
  void _marcarFinalizada() {
    _listarTarefas();
    final id = _lerId('Digite o ID da tarefa para marcar/desmarcar: ');
    if (id == null) {
      print(' ID inválido.');
      return;
    }

    stdout.write('Marcar como (F)inalizada ou (P)endente? ');
    final opcao = _lerEntrada().toUpperCase();
    bool status;
    String statusTexto;

    if (opcao == 'F') {
      status = true;
      statusTexto = 'finalizada';
    } else if (opcao == 'P') {
      status = false;
      statusTexto = 'pendente';
    } else {
      print(' Opção inválida.');
      return;
    }

    if (_gerenciador.marcarFinalizada(id, status)) {
      print('\n Tarefa $id marcada como $statusTexto com sucesso!');
    } else {
      print(' Tarefa com ID $id não encontrada.');
    }
  }

  void _excluirTarefa() {
    _listarTarefas();
    final id = _lerId('Digite o ID da tarefa para EXCLUIR: ');
    if (id == null) {
      print(' ID inválido.');
      return;
    }

    if (_gerenciador.excluirTarefa(id)) {
      print('\n Tarefa $id excluída com sucesso!');
    } else {
      print(' Tarefa com ID $id não encontrada.');
    }
  }

  void run() {
    var continuar = true;
    while (continuar) {
      _exibirMenu();
      final opcao = _lerEntrada();

      switch (opcao) {
        case '1':
          _criarNovaTarefa();
          break;
        case '2':
          _listarTarefas();
          break;
        case '3':
          _editarTarefa();
          break;
        case '4':
          _marcarFinalizada();
          break;
        case '5':
          _excluirTarefa();
          break;
        case '0':
          continuar = false;
          print('\n Saindo do Gerenciador de Tarefas. Thau!');
          break;
        default:
          print('\nOpção inválida. Tente novamente.');
      }
    }
  }
}

void main() {
  final app = AppCLI();
  app.run();
}