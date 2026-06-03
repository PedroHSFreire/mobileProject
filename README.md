# 💰 FinanceApp - Controle Financeiro Pessoal

Aplicativo multiplataforma (Android, iOS, Web) para gerenciamento de finanças pessoais, com suporte a investimentos, orçamentos mensais, autenticação biométrica e integração com APIs do mercado financeiro.

![Flutter](https://img.shields.io/badge/Flutter-3.22-blue)
![Dart](https://img.shields.io/badge/Dart-3.0-blue)
![Supabase](https://img.shields.io/badge/Supabase-2.0-green)
![License](https://img.shields.io/badge/License-MIT-yellow)

---

## 📱 Funcionalidades

- 🔐 **Autenticação completa** – Login, cadastro e recuperação de senha via Supabase.
- 📊 **Dashboard intuitivo** – Saldo mensal, evolução de receitas/despesas, gastos por categoria.
- 💸 **Gestão de transações** – CRUD completo, filtros por tipo/categoria, transações recorrentes.
- 📈 **Carteira de investimentos** – Consulta de ações (Brapi + Alpha Vantage), gráficos históricos, cálculo de rentabilidade.
- 🧮 **Calculadora financeira** – Juros compostos diretamente na tela inicial.
- 🌓 **Tema claro/escuro** – Interface moderna com suporte nativo a ambos os modos.
- 🦾 **Biometria (opcional)** – Login com impressão digital para maior segurança.

---

## 🛠️ Tecnologias Utilizadas

| Área                        | Tecnologia                                     |
| --------------------------- | ---------------------------------------------- |
| **Framework**               | Flutter 3.22 + Dart 3.0                        |
| **Gerenciamento de estado** | Riverpod (Providers + StateNotifier)           |
| **Navegação**               | go_router (ShellRoute + redirecionamento)      |
| **Backend e Autenticação**  | Supabase (Auth + Database Realtime)            |
| **APIs de Ações**           | Brapi (prioritária) + Alpha Vantage (fallback) |
| **Armazenamento local**     | SharedPreferences (tema, biometria)            |
| **Gráficos**                | fl_chart                                       |
| **Ícones**                  | iconsax                                        |
| **Animações**               | flutter_animate                                |
| **Fontes**                  | Google Fonts (Outfit + Inter)                  |

---

## 🚀 Como Executar o Projeto

### Pré‑requisitos

- Flutter SDK (≥3.22) instalado e configurado ([guia oficial](https://docs.flutter.dev/get-started/install)).
- Editor de sua preferência (VS Code, Android Studio, IntelliJ).
- Conta gratuita no [Supabase](https://supabase.com) (para criar o projeto e obter as chaves).
- Conta no [Brapi](https://brapi.dev) (recomendado para dados de ações brasileiras).
- Chave gratuita da [Alpha Vantage](https://www.alphavantage.co/support/#api-key) (fallback).
