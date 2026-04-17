import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';
import 'package:ironkey/models/password_complexity.dart';
import 'package:ironkey/passaword_generator.dart';
import 'package:ironkey/password_type_enum.dart';
import 'package:ironkey/pin_password_generator.dart';
import 'package:ironkey/standard_password_generator.dart';

void main() {
  runApp(const IronKeyApp());
}

class IronKeyApp extends StatelessWidget {
  const IronKeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const IronKeyScreen(),
    );
  }
}

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  final TextEditingController _passwordController = TextEditingController();

  int maxCharacters = 12;
  bool isEditable = false;

  bool includeUppercase = true;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = false;

  PasswordTypeEnum passwordTypeSelected = PasswordTypeEnum.pin;
  PasswordComplexity passwordComplexity = PasswordComplexity.medium;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Senha copiada!')));
  }

  void generatePassword() {
    final PasswordGenerator generator;

    switch (passwordTypeSelected) {
      case PasswordTypeEnum.pin:
        generator = PinPasswordGenerator();
        break;

      case PasswordTypeEnum.standard:
        generator = StandardPasswordGenerator(
          includeLowercase: includeLowercase,
          includeUppercase: includeUppercase,
          includeNumbers: includeNumbers,
          includeSymbols: includeSymbols,
        );
        break;
    }

    setState(() {
      _passwordController.text = generator.generate(maxCharacters);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 150,
                          height: 150,
                          child: Image.asset(
                            "assets/images/images.jpg",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Sua senha segura",
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        maxLength: maxCharacters,
                        decoration: InputDecoration(
                          labelText: "Password",
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: _passwordController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    copyPassword(_passwordController.text);
                                  },
                                  icon: const Icon(Icons.copy),
                                )
                              : null,
                        ),
                      ),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text("Tipo de senha"),
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              value: PasswordTypeEnum.pin,
                              groupValue: passwordTypeSelected,
                              title: const Text("PIN"),
                              onChanged: (value) {
                                setState(() {
                                  passwordTypeSelected = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile(
                              value: PasswordTypeEnum.standard,
                              groupValue: passwordTypeSelected,
                              title: const Text("Padrão"),
                              onChanged: (value) {
                                setState(() {
                                  passwordTypeSelected = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),
                      const SizedBox(height: 20),

                      if (isEditable) ...[
                        const SizedBox(height: 20),
                        DropdownButtonFormField<PasswordComplexity>(
                          value: passwordComplexity,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Complexidade da senha',
                            border: OutlineInputBorder(),
                          ),
                          items: PasswordComplexity.values.map((complexity) {
                            return DropdownMenuItem(
                              value: complexity,
                              child: Text(complexity.title),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              passwordComplexity = value!;
                            });
                          },
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tamanho da senha: $maxCharacters"),
                        ),
                        Slider(
                          value: maxCharacters.toDouble(),
                          min: 4,
                          max: 12,
                          onChanged: (value) {
                            setState(() {
                              maxCharacters = value.toInt();
                            });
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: const Text("Maiúsculas"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeUppercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeUppercase = value ?? false;
                                  });
                                },
                              ),
                            ),

                            Expanded(
                              child: CheckboxListTile(
                                title: const Text("Minuscula"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeLowercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeLowercase = value ?? false;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: const Text("Números"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeNumbers,
                                onChanged: (value) {
                                  setState(() {
                                    includeNumbers = value ?? false;
                                  });
                                },
                              ),
                            ),

                            Expanded(
                              child: CheckboxListTile(
                                title: const Text("Símbolos"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: includeSymbols,
                                onChanged: (value) {
                                  setState(() {
                                    includeSymbols = value ?? false;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              Divider(color: colorScheme.outline),

              Row(
                children: [
                  Icon(isEditable ? Icons.lock_open : Icons.lock),
                  const SizedBox(width: 8),
                  const Text("Permite editar a senha?"),
                  const Spacer(),
                  Switch(
                    value: isEditable,
                    onChanged: (value) {
                      setState(() {
                        isEditable = value;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: generatePassword,
                  child: const Text("Gerar Senha"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
