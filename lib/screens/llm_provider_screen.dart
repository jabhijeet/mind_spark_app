import 'dart:async';
import 'package:flutter/material.dart';
import '../models/llm_config.dart';
import '../services/encryption_service.dart';
import '../services/llm_config_service.dart';
import '../services/llm_service.dart';

class LLMProviderScreen extends StatefulWidget {
  const LLMProviderScreen({super.key});

  @override
  State<LLMProviderScreen> createState() => _LLMProviderScreenState();
}

class _LLMProviderScreenState extends State<LLMProviderScreen> {
  late LLMConfig _config;
  bool _isLoading = true;
  bool _testInProgress = false;
  String _testResult = '';

  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();

  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _isLoading = true);
    final config = await LLMConfigService.getCurrentConfig();

    setState(() {
      _config = config;
      _apiKeyController.text = config.apiKey;
      _baseUrlController.text = config.baseUrl;
      _modelController.text = config.model;
      _isLoading = false;
    });
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 800), _saveConfig);
  }

  Future<void> _saveConfig() async {
    final updatedConfig = _config.copyWith(
      apiKey: _apiKeyController.text.trim(),
      baseUrl: _baseUrlController.text.trim(),
      model: _modelController.text.trim(),
      enabled: true, // Always enabled
    );
    await LLMConfigService.saveConfig(updatedConfig);
    if (!mounted) return;
    setState(() => _config = updatedConfig);
    // No snackbar for auto-save
  }

  Future<void> _testConnection() async {
    setState(() {
      _testInProgress = true;
      _testResult = '';
    });
    try {
      final service = LLMService(
        config: _config,
        encryptionService: EncryptionService.isInitialized
            ? EncryptionService.instance
            : null,
      );
      final success = await service.testConnection();
      setState(() {
        _testResult = success ? 'Connection successful!' : 'Connection failed';
      });
    } catch (e) {
      setState(() {
        _testResult = 'Error: $e';
      });
    } finally {
      setState(() => _testInProgress = false);
    }
  }

  @override
  void dispose() {
    if (_saveTimer?.isActive ?? false) {
      _saveTimer?.cancel();
      _saveConfig();
    } else {
      _saveTimer?.cancel();
    }
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Provider Configuration'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Provider selection
            _buildProviderSection(),
            const SizedBox(height: 24),
            // Info card
            _buildInfoCard(),
            const SizedBox(height: 24),
            // API Key
            _buildApiKeySection(),
            const SizedBox(height: 24),
            // Base URL
            _buildBaseUrlSection(),
            const SizedBox(height: 24),
            // Model
            _buildModelSection(),
            const SizedBox(height: 32),
            // Test connection button
            _buildTestButton(),
            if (_testResult.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                _testResult,
                style: TextStyle(
                  color: _testResult.contains('successful')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProviderSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI Provider',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: LLMProvider.values.map((provider) {
            final isSelected = _config.provider == provider;
            return ChoiceChip(
              label: Text(provider.displayName),
              selected: isSelected,
              onSelected: (selected) async {
                if (selected) {
                  final savedConfigForProvider = await LLMConfigService.loadConfigForProvider(provider);
                  setState(() {
                    if (savedConfigForProvider != null) {
                      _config = savedConfigForProvider;
                      _apiKeyController.text = _config.apiKey;
                      _baseUrlController.text = _config.baseUrl.isNotEmpty ? _config.baseUrl : provider.baseUrl;
                      _modelController.text = _config.model.isNotEmpty ? _config.model : provider.defaultModel;
                    } else {
                      _config = _config.copyWith(provider: provider, apiKey: '', baseUrl: provider.baseUrl, model: provider.defaultModel);
                      _apiKeyController.text = '';
                      _baseUrlController.text = provider.baseUrl;
                      _modelController.text = provider.defaultModel;
                    }
                  });
                  _scheduleSave();
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.primaryContainer.withValues(alpha: 0.3)
            : colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'About AI Integration',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Generate IQ test questions using AI. Select a provider, enter your API key, and configure your model.',
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeySection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'API Key',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _apiKeyController,
          decoration: const InputDecoration(
            hintText: 'Enter your API key',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.key),
          ),
          obscureText: true,
          onChanged: (value) {
            setState(() {
              _config = _config.copyWith(apiKey: value);
            });
            _scheduleSave();
          },
        ),
        const SizedBox(height: 8),
        Text(
          _config.provider == LLMProvider.ollama
              ? 'Ollama does not require an API key for local use.'
              : _apiKeyController.text.trim().isNotEmpty
                  ? 'API Key is securely set. You can update it here.'
                  : 'API Key is required to use ${_config.provider.displayName}.',
          style: TextStyle(
            fontSize: 14,
            color: _apiKeyController.text.trim().isNotEmpty || _config.provider == LLMProvider.ollama
                ? colorScheme.onSurface.withValues(alpha: 0.6)
                : colorScheme.error,
          ),
        ),
      ],
    );
  }

  Widget _buildBaseUrlSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Base URL',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _baseUrlController,
          decoration: const InputDecoration(
            hintText: 'API endpoint URL',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.link),
          ),
          onChanged: (value) {
            setState(() {
              _config = _config.copyWith(baseUrl: value);
            });
            _scheduleSave();
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Default: ${_config.provider.baseUrl}',
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildModelSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Model',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _modelController,
          decoration: const InputDecoration(
            hintText: 'Model name (e.g., gpt-3.5-turbo)',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.model_training),
          ),
          onChanged: (value) {
            setState(() {
              _config = _config.copyWith(model: value);
            });
            _scheduleSave();
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Default: ${_config.provider.defaultModel}',
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTestButton() {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _testInProgress ? null : _testConnection,
        icon: _testInProgress
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.wifi_tethering),
        label: Text(_testInProgress ? 'Testing...' : 'Test Connection'),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
