import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const MyApp());

enum DeviceType { Light, Fan, AC, Camera }

class Device {
  final String id;
  String name;
  DeviceType type;
  String room;
  bool isOn;
  double level; // brightness or speed 0-100

  Device({
    required this.id,
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.level = 50,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    return MaterialApp(
      title: 'Smart Home Dashboard',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        primarySwatch: Colors.indigo,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 2.0),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 14.0),
        ),
      ),
      home: const SmartHomeDashboard(),
    );
  }
}

class SmartHomeDashboard extends StatefulWidget {
  const SmartHomeDashboard({super.key});

  @override
  State<SmartHomeDashboard> createState() => _SmartHomeDashboardState();
}

class _SmartHomeDashboardState extends State<SmartHomeDashboard> {
  final List<Device> _devices = [
    Device(id: '1', name: 'Living Room Light', type: DeviceType.Light, room: 'Living Room', isOn: true, level: 80),
    Device(id: '2', name: 'Bedroom Fan', type: DeviceType.Fan, room: 'Bedroom', isOn: false, level: 30),
    Device(id: '3', name: 'Main AC', type: DeviceType.AC, room: 'Living Room', isOn: false, level: 22),
    Device(id: '4', name: 'Door Camera', type: DeviceType.Camera, room: 'Entrance', isOn: true),
  ];

  void _toggleDevice(String id, bool value) {
    setState(() {
      final d = _devices.firstWhere((e) => e.id == id);
      d.isOn = value;
    });
  }

  void _updateDeviceLevel(String id, double newLevel) {
    setState(() {
      final d = _devices.firstWhere((e) => e.id == id);
      d.level = newLevel;
    });
  }

  void _addDevice(Device device) {
    setState(() => _devices.add(device));
  }

  void _showAddDeviceDialog() {
    final _nameCtrl = TextEditingController();
    final _roomCtrl = TextEditingController();
    DeviceType type = DeviceType.Light;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Device'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Device name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<DeviceType>(
                  value: type,
                  items: DeviceType.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                      .toList(),
                  onChanged: (v) => type = v ?? DeviceType.Light,
                  decoration: const InputDecoration(labelText: 'Device type'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _roomCtrl,
                  decoration: const InputDecoration(labelText: 'Room name'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = _nameCtrl.text.trim();
                final room = _roomCtrl.text.trim();
                if (name.isEmpty || room.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter name and room')));
                  return;
                }
                final id = Random().nextInt(1 << 31).toString();
                final newDevice = Device(id: id, name: name, type: type, room: room, isOn: false);
                _addDevice(newDevice);
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  int _calculateCrossAxisCount(double width) {
    if (width >= 1000) return 4;
    if (width >= 700) return 3;
    if (width >= 450) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final crossAxisCount = _calculateCrossAxisCount(width);
    final activeDevices = _devices.where((d) => d.isOn).length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: const Text('Smart Home Dashboard'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: CircleAvatar(child: Text('W')),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Beautiful Overview Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.indigo.shade700,
                    Colors.purple.shade600,
                    Colors.blue.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with icon
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.space_dashboard,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Home Overview',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Stats in a row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Total Devices
                        _buildStatItem(
                          icon: Icons.devices,
                          value: _devices.length.toString(),
                          label: 'Total Devices',
                          color: Colors.amber.shade300,
                        ),

                        // Active Devices
                        _buildStatItem(
                          icon: Icons.power,
                          value: activeDevices.toString(),
                          label: 'Active Now',
                          color: Colors.green.shade300,
                        ),

                        // Efficiency
                        _buildStatItem(
                          icon: Icons.energy_savings_leaf,
                          value: '${((activeDevices / _devices.length) * 100).toInt()}%',
                          label: 'Efficiency',
                          color: Colors.cyan.shade300,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Status message
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            activeDevices > 0 ? Icons.check_circle : Icons.info,
                            color: activeDevices > 0 ? Colors.green.shade300 : Colors.blue.shade200,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activeDevices > 0
                                  ? '${activeDevices} device${activeDevices == 1 ? '' : 's'} running smoothly'
                                  : 'All devices are off',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Grid of device cards
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemCount: _devices.length,
                itemBuilder: (context, index) {
                  final device = _devices[index];
                  return DeviceCard(
                    device: device,
                    onToggle: (val) => _toggleDevice(device.id, val),
                    onTap: () async {
                      final res = await Navigator.push<bool?>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeviceDetailsScreen(
                            device: device,
                            onLevelChanged: (lvl) => _updateDeviceLevel(device.id, lvl),
                          ),
                        ),
                      );
                      if (res == true) setState(() {});
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDeviceDialog,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

// ... (Keep the DeviceCard and DeviceDetailsScreen classes exactly the same as in the previous code)

class DeviceCard extends StatefulWidget {
  final Device device;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  const DeviceCard({super.key, required this.device, required this.onToggle, required this.onTap});

  @override
  State<DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late final AnimationController _controller;

  // Device-specific background colors (fallback when images don't load)
  final Map<DeviceType, Color> _deviceColors = {
    DeviceType.Light: Colors.amber.shade700,
    DeviceType.Fan: Colors.blue.shade700,
    DeviceType.AC: Colors.teal.shade700,
    DeviceType.Camera: Colors.purple.shade700,
  };

  // Device-specific background images
  final Map<DeviceType, String> _deviceImages = {
    DeviceType.Light: 'assets/light.png',
    DeviceType.Fan: 'assets/fan.png',
    DeviceType.AC: 'assets/ac.png',
    DeviceType.Camera: 'assets/camera.png',
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _controller.addListener(() {
      setState(() {
        _scale = 1.0 + 0.03 * _controller.value;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _iconFor(DeviceType t, double size) {
    switch (t) {
      case DeviceType.Light:
        return Icon(Icons.lightbulb, size: size, color: Colors.white);
      case DeviceType.Fan:
        return Icon(Icons.toys, size: size, color: Colors.white);
      case DeviceType.AC:
        return Icon(Icons.ac_unit, size: size, color: Colors.white);
      case DeviceType.Camera:
        return Icon(Icons.videocam, size: size, color: Colors.white);
    }
  }

  Color getDeviceSpecificColor(DeviceType type) {
    return _deviceColors[type] ?? _deviceColors[DeviceType.Light]!;
  }

  String getDeviceSpecificImage(DeviceType type) {
    return _deviceImages[type] ?? _deviceImages[DeviceType.Light]!;
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    final bgColor = getDeviceSpecificColor(d.type);
    final bgAsset = getDeviceSpecificImage(d.type);

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      child: Transform.scale(
        scale: _scale,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Background with gradient based on device type
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          bgColor,
                          bgColor.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Image.asset(
                      bgAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // If image fails to load, show only the gradient background
                        return Container();
                      },
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(color: Colors.black.withOpacity(0.2)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: d.isOn
                                  ? Colors.white.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _iconFor(d.type, 28),
                          ),
                          const Spacer(),
                          Switch(
                            value: d.isOn,
                            onChanged: (v) => widget.onToggle(v),
                            activeColor: Colors.white,
                            activeTrackColor: Colors.white70,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${d.room} • ${d.type.name}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Text(
                        'Status: ${d.isOn ? 'ON' : 'OFF'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      if (d.type == DeviceType.Light || d.type == DeviceType.Fan) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: d.level / 100.0,
                                minHeight: 6,
                                backgroundColor: Colors.white24,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${d.level.toInt()}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DeviceDetailsScreen extends StatefulWidget {
  final Device device;
  final ValueChanged<double> onLevelChanged;

  const DeviceDetailsScreen({super.key, required this.device, required this.onLevelChanged});

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  late double _level;

  // Device-specific background colors
  final Map<DeviceType, Color> _deviceColors = {
    DeviceType.Light: Colors.amber.shade700,
    DeviceType.Fan: Colors.blue.shade700,
    DeviceType.AC: Colors.teal.shade700,
    DeviceType.Camera: Colors.purple.shade700,
  };

  // Device-specific background images
  final Map<DeviceType, String> _deviceImages = {
    DeviceType.Light: 'assets/light.png',
    DeviceType.Fan: 'assets/fan.png',
    DeviceType.AC: 'assets/ac.png',
    DeviceType.Camera: 'assets/camera.png',
  };

  @override
  void initState() {
    super.initState();
    _level = widget.device.level;
  }

  Color getDeviceSpecificColor(DeviceType type) {
    return _deviceColors[type] ?? _deviceColors[DeviceType.Light]!;
  }

  String getDeviceSpecificImage(DeviceType type) {
    return _deviceImages[type] ?? _deviceImages[DeviceType.Light]!;
  }

  Widget _largeIcon(DeviceType t) {
    switch (t) {
      case DeviceType.Light:
        return Icon(Icons.lightbulb, size: 120, color: Colors.white);
      case DeviceType.Fan:
        return Icon(Icons.toys, size: 120, color: Colors.white);
      case DeviceType.AC:
        return Icon(Icons.ac_unit, size: 120, color: Colors.white);
      case DeviceType.Camera:
        return Icon(Icons.videocam, size: 120, color: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    final bgColor = getDeviceSpecificColor(d.type);
    final bgAsset = getDeviceSpecificImage(d.type);

    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ),
      body: Stack(
        children: [
          // Background with gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    bgColor,
                    bgColor.withOpacity(0.8),
                    bgColor.withOpacity(0.6),
                  ],
                ),
              ),
              child: Image.asset(
                bgAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // If image fails to load, show only the gradient background
                  return Container();
                },
              ),
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.1))),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(child: _largeIcon(d.type)),
                  const SizedBox(height: 12),
                  Text(d.room,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Status: ${d.isOn ? 'ON' : 'OFF'}',
                      style: const TextStyle(fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 20),
                  if (d.type == DeviceType.Light || d.type == DeviceType.Fan) ...[
                    Text(
                      '${d.type == DeviceType.Light ? 'Brightness' : 'Speed'}: ${_level.toInt()}%',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Slider(
                      value: _level,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: '${_level.toInt()}%',
                      onChanged: (v) {
                        setState(() => _level = v);
                        widget.onLevelChanged(v);
                      },
                      activeColor: Colors.white,
                      inactiveColor: Colors.white24,
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => d.isOn = !d.isOn);
                    },
                    icon: Icon(d.isOn ? Icons.power_settings_new : Icons.power_off),
                    label: Text(d.isOn ? 'Turn OFF' : 'Turn ON'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: bgColor,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}