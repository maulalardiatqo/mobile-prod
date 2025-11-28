import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;

class MenuIcon extends StatelessWidget {
  const MenuIcon({
    super.key,
    required this.text,
    required this.action,
    required this.counter,
    required this.counterConfirm,
  });

  final String text;
  final String counter;
  final String counterConfirm;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: InkWell(
        onTap: action,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
          decoration: BoxDecoration(
            color: const Color.fromARGB(65, 33, 149, 243),
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(
                Icons.list,
                color: Colors.blue,
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Text(text),
              ),
              counter == '0'
                  ? const SizedBox.shrink()
                  : badges.Badge(
                      badgeContent: Text(
                        counter.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      position: badges.BadgePosition.topEnd(),
                    ),
              const SizedBox(width: 8.0),
              counterConfirm == '0'
                  ? const SizedBox.shrink()
                  : Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color:
                            Colors.red, // Change the color to your badge color
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        '${counterConfirm.toString()} confirmation',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.0, // Adjust the font size as needed
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
