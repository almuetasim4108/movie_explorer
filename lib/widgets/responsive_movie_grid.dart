import 'package:flutter/material.dart';

class ResponsiveMovieGrid extends StatelessWidget {
  const ResponsiveMovieGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 16),
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          return SliverGrid.builder(
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _crossAxisCountFor(constraints.crossAxisExtent),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.56,
            ),
            itemBuilder: itemBuilder,
          );
        },
      ),
    );
  }

  static int _crossAxisCountFor(double width) {
    return switch (width) {
      >= 900 => 5,
      >= 700 => 4,
      >= 520 => 3,
      _ => 2,
    };
  }
}
