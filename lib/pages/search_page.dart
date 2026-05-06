import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with TickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fadeAnimation;

  TextEditingController searchController = TextEditingController();

  List<Map<String, String>> data = [
    {
      "nama": "Singkong",
      "deskripsi": "Umbi akar yang kaya karbohidrat"
    },
    {
      "nama": "Keladi",
      "deskripsi": "Tanaman talas dengan daun lebar"
    },
  ];

  List<Map<String, String>> filteredData = [];

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    filteredData = data;

    controller.forward();
  }

  void search(String query) {
    final results = data.where((item) {
      final nama = item["nama"]!.toLowerCase();
      return nama.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredData = results;
    });
  }

  Widget buildItem(Map<String, String> item) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [
              Color(0xff56ab2f),
              Color(0xffa8e063),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.eco, color: Colors.white, size: 35),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["nama"]!,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item["deskripsi"]!,
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cari Tanaman"),
        backgroundColor: const Color(0xff355C3A),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xff355C3A),
              Color(0xff6B8E23),
              Color(0xffC1D37F),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // SEARCH BAR
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: search,
                  decoration: const InputDecoration(
                    hintText: "Cari singkong / keladi...",
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(15),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // LIST HASIL
              Expanded(
                child: filteredData.isEmpty
                    ? const Center(
                        child: Text(
                          "Data tidak ditemukan",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) {
                          return buildItem(filteredData[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}