import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const JokeListScreen(),
    );
  }
}

class JokeListScreen extends StatefulWidget {
  const JokeListScreen({super.key});

  @override
  State<JokeListScreen> createState() => _JokeListScreenState();
}

class _JokeListScreenState extends State<JokeListScreen> {
  // 1. เปลี่ยนจากตัวแปรเดี่ยว ให้เป็น List เพื่อเก็บข้อมูลหลายๆ ตัว
  List _jokesList = []; 
  bool _isLoading = false;
  String _errorMessage = "";

  Future<void> fetchJokes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = ""; 
    });

    // เปลี่ยน URL เป็น IP สำหรับ Emulator ของคุณ
    final url = Uri.parse('http://10.0.2.2:5000/api/Products'); 

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // แปลงข้อมูล JSON ที่ได้มา (ซึ่งเป็น List ของ Object)
        final List data = jsonDecode(response.body);
        
        // 2. อัปเดต State โดยเอาข้อมูลทั้ง List ไปเก็บไว้ใน _jokesList
        setState(() {
          _jokesList = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "เกิดข้อผิดพลาด: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "ไม่สามารถเชื่อมต่อเครื่องคอมพิวเตอร์ (Localhost) ได้";
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchJokes(); // ให้ดึงข้อมูลทันทีที่เปิดหน้านี้ขึ้นมา
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data List จาก Localhost'),
        backgroundColor: Colors.blueAccent,
      ),
      // 3. ส่วนแสดงผลบนหน้าจอ (UI)
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // แสดงตอนกำลังโหลด
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red))) // แสดงตอน Error
              : _jokesList.isEmpty
                  ? const Center(child: Text('ไม่มีข้อมูลในระบบ')) // แสดงตอน List ว่างเปล่า
                  : ListView.builder( // วนลูปแสดงผล List ข้อมูลทั้งหมด
                      itemCount: _jokesList.length,
                      itemBuilder: (context, index) {
                        // ดึงข้อมูลแถวปัจจุบัน (index) ออกมาเก็บไว้ในตัวแปร item
                        final item = _jokesList[index] as Map<String, dynamic>;

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailScreen(item: item),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: ListTile(
                                leading: Hero(
                                  tag: 'product-avatar-${item['id'] ?? index}',
                                  child: CircleAvatar(
                                    backgroundColor: Colors.blueAccent,
                                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                                  ),
                                ),
                                title: Text(
                                  item['name'] ?? 'ไม่มีข้อความ',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                    item['description'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.grey[700], fontStyle: FontStyle.italic),
                                  ),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '฿${item['price'] ?? item['Price'] ?? 0}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.blueAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    _buildStockChip(item['stock'] ?? item['Stock'] ?? 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchJokes, // กดเพื่อ Refresh ข้อมูลใหม่
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildStockChip(int stock) {
    Color color;
    String text;
    if (stock > 10) {
      color = Colors.green;
      text = 'มีสินค้า ($stock)';
    } else if (stock > 0) {
      color = Colors.orange;
      text = 'เหลือน้อย ($stock)';
    } else {
      color = Colors.red;
      text = 'หมด';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> item;

  const ProductDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final int stock = item['stock'] ?? item['Stock'] ?? 0;
    final num rawPrice = item['price'] ?? item['Price'] ?? 0;
    final double price = rawPrice.toDouble();
    final String name = item['name'] ?? 'ไม่มีข้อความ';
    final String description = item['description'] ?? 'ไม่มีรายละเอียดสินค้า';
    final dynamic id = item['id'] ?? item['Id'] ?? '';

    Color stockColor;
    String stockText;
    if (stock > 10) {
      stockColor = Colors.green;
      stockText = 'มีสินค้าในคลัง ($stock ชิ้น)';
    } else if (stock > 0) {
      stockColor = Colors.orange;
      stockText = 'สินค้าเหลือน้อย ($stock ชิ้น)';
    } else {
      stockColor = Colors.red;
      stockText = 'สินค้าหมดคลัง';
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('รายละเอียดสินค้า'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.indigoAccent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              child: Column(
                children: [
                  Hero(
                    tag: 'product-avatar-$id',
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white.withOpacity(0.9),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 50,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'รหัสสินค้า: #$id',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ข้อมูลสินค้า',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ราคาขาย:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            '฿${price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'สถานะสินค้า:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: stockColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: stockColor.withOpacity(0.5)),
                            ),
                            child: Text(
                              stockText,
                              style: TextStyle(
                                color: stockColor,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      const Text(
                        'รายละเอียดเพิ่มเติม:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('กลับสู่หน้ารายการ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}