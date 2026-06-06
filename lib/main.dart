import 'package:flutter/material.dart';

void main() => runApp(const BootableUSBApp());
class BootableUSBApp extends StatelessWidget {
  const BootableUSBApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(title: '启动盘制作工具', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.orange, useMaterial3: true, brightness: Brightness.light),
    darkTheme: ThemeData(colorSchemeSeed: Colors.orange, useMaterial3: true, brightness: Brightness.dark),
    home: const BootableUSBHomePage());
}

class BootableUSBHomePage extends StatefulWidget {
  const BootableUSBHomePage({super.key});
  @override
  State<BootableUSBHomePage> setState() => _BootableUSBHomePageState();
}

class _BootableUSBHomePageState extends State<BootableUSBHomePage> {
  String? _selectedISO;
  String? _selectedUSB;
  String _format = 'FAT32';
  bool _writing = false;
  double _progress = 0;
  String _status = '就绪';

  final _isos = ['ubuntu-22.04-desktop-amd64.iso', 'windows-11.iso', 'fedora-39.iso', 'macos-sonoma.dmg'];
  final _usbs = ['USB-DISK-32GB (E:)', 'KINGSTON-64GB (F:)', 'SANDISK-128GB (G:)'];
  final _formats = ['FAT32', 'NTFS', 'exFAT', 'EXT4'];

  void _write() {
    if (_selectedISO == null || _selectedUSB == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请选择ISO文件和U盘'), behavior: SnackBarBehavior.floating));
      return;
    }
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('⚠️ 警告'), content: Text('即将格式化「$_selectedUSB」并写入启动盘。\n\n此操作将清除U盘所有数据！'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')), FilledButton(onPressed: () { Navigator.pop(ctx); _startWrite(); }, style: FilledButton.styleFrom(backgroundColor: Colors.red), child: const Text('开始写入'))],
    ));
  }

  void _startWrite() {
    setState(() { _writing = true; _progress = 0; _status = '格式化中...'; });
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 150));
      setState(() {
        _progress += 0.005;
        if (_progress < 0.1) _status = '格式化中...';
        else if (_progress < 0.9) _status = '写入中... (${(_progress * 100).toInt()}%)';
        else _status = '验证中...';
      });
      if (_progress >= 1) { setState(() { _writing = false; _status = '写入完成！'; }); return false; }
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('💿 启动盘制作'), centerTitle: true),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ISO选择
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('① 选择ISO镜像', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ..._isos.map((iso) => RadioListTile<String>(value: iso, groupValue: _selectedISO, onChanged: _writing ? null : (v) => setState(() => _selectedISO = v), title: Text(iso, style: const TextStyle(fontSize: 13)), dense: true)),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: _writing ? null : () {}, icon: const Icon(Icons.file_open), label: const Text('浏览其他ISO文件')),
        ]))),
        const SizedBox(height: 12),
        // USB选择
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('② 选择U盘', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ..._usbs.map((usb) => RadioListTile<String>(value: usb, groupValue: _selectedUSB, onChanged: _writing ? null : (v) => setState(() => _selectedUSB = v), title: Text(usb, style: const TextStyle(fontSize: 13)), dense: true, secondary: const Icon(Icons.usb, color: Colors.orange))),
        ]))),
        const SizedBox(height: 12),
        // 格式选择
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('③ 选择文件系统', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: _formats.map((f) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(f), selected: _format == f, onSelected: _writing ? null : (_) => setState(() => _format = f)))).toList())),
        ]))),
        const SizedBox(height: 16),
        // 写入进度
        if (_writing || _status == '写入完成！') Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Icon(_writing ? Icons.hourglass_top : Icons.check_circle, size: 48, color: _writing ? Colors.orange : Colors.green),
          const SizedBox(height: 8),
          Text(_status, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _writing ? Colors.orange : Colors.green)),
          if (_writing) ...[const SizedBox(height: 12), LinearProgressIndicator(value: _progress, backgroundColor: Colors.grey.shade200, color: Colors.orange), const SizedBox(height: 4), Text('${(_progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold))],
        ]))),
        const SizedBox(height: 16),
        // 写入按钮
        SizedBox(width: double.infinity, height: 56, child: FilledButton.icon(
          onPressed: _writing ? null : _write,
          icon: Icon(_writing ? Icons.hourglass_top : Icons.usb),
          label: Text(_writing ? '写入中...' : '开始制作启动盘'),
          style: FilledButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        )),
        const SizedBox(height: 12),
        // 提示
        Card(color: Colors.amber.shade50, child: const Padding(padding: EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.info, color: Colors.amber), SizedBox(width: 8), Text('使用提示', style: TextStyle(fontWeight: FontWeight.bold))]),
          SizedBox(height: 8),
          Text('• 写入前请备份U盘数据\n• 建议使用USB 3.0以上U盘\n• Windows ISO建议使用NTFS格式\n• Linux ISO建议使用FAT32格式', style: TextStyle(fontSize: 13)),
        ]))),
      ])),
    );
  }
}
