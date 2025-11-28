# To-Do List Infornet

## Integração com API

### Autenticação
- **Endpoint**: `POST http://lf.infornet.com.br:3010/auth`
- **Headers**: 
  - `x-login: testeFlutter`
  - `x-senha: #Qsy&_@73bh`

### Get Todos
- **Endpoint**: `GET http://lf.infornet.com.br:3010/todos`
- **Headers**: 
  - `Authorization: Bearer <TOKEN>`

## Testes

O projeto inclui:
- **Unit Tests**: Teste de casos de uso com dependências mockadas
- **Widget Tests**: Teste de interação e componentes de UI

Rode os testes com:
```bash
flutter test
```

## Rodando a aplicação

1. Instalar dependências:
```bash
flutter pub get
```

2. Rodar o app:
```bash
flutter run
```
