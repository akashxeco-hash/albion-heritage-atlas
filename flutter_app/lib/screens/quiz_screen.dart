import 'package:flutter/material.dart';

import '../models/heritage_item.dart';

class QuizScreen extends StatefulWidget {
  final HeritageCatalog catalog;

  const QuizScreen({super.key, required this.catalog});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _category = 'All';
  int _index = 0;
  int _score = 0;
  int _streak = 0;
  int? _picked;
  bool _finished = false;

  List<QuizQuestion> get _pool {
    if (_category == 'All') return widget.catalog.quizQuestions;
    final filtered = widget.catalog.quizQuestions
        .where((q) => q.category == _category)
        .toList();
    return filtered.isEmpty ? widget.catalog.quizQuestions : filtered;
  }

  void _reset() {
    setState(() {
      _index = 0;
      _score = 0;
      _streak = 0;
      _picked = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pool = _pool;
    final cats =
        widget.catalog.quizQuestions.map((q) => q.category).toSet().toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Heritage Quiz',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(
            labelText: 'Topic',
            isDense: true,
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: 'All', child: Text('All Topics')),
            ...cats.map(
              (c) => DropdownMenuItem(
                value: c,
                child: Text(widget.catalog.categoryById(c)?.name ?? c),
              ),
            ),
          ],
          onChanged: (v) {
            if (v != null) {
              _category = v;
              _reset();
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('Score', style: TextStyle(fontSize: 12)),
                      Text(
                        '$_score/${pool.length}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('Streak', style: TextStyle(fontSize: 12)),
                      Text(
                        '$_streak',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_finished)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Final Score: $_score / ${pool.length}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reset,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Builder(
            builder: (context) {
              final cur = pool[_index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Question ${_index + 1} of ${pool.length}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cur.question,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontFamily: 'Georgia',
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(cur.options.length, (i) {
                        final selected = _picked == i;
                        final isRight = i == cur.answer;
                        Color? bg;
                        if (_picked != null) {
                          if (isRight) {
                            bg = Colors.green.withValues(alpha: 0.16);
                          } else if (selected) {
                            bg = Colors.red.withValues(alpha: 0.16);
                          }
                        }
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            tileColor: bg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: Colors.grey.withValues(alpha: 0.35),
                              ),
                            ),
                            title: Text(cur.options[i]),
                            onTap: _picked != null
                                ? null
                                : () {
                                    setState(() {
                                      _picked = i;
                                      if (i == cur.answer) {
                                        _score++;
                                        _streak++;
                                      } else {
                                        _streak = 0;
                                      }
                                    });
                                  },
                          ),
                        );
                      }),
                      if (_picked != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          cur.explanation,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: () {
                              setState(() {
                                if (_index + 1 < pool.length) {
                                  _index++;
                                  _picked = null;
                                } else {
                                  _finished = true;
                                }
                              });
                            },
                            child: Text(
                              _index + 1 < pool.length
                                  ? 'Next Question'
                                  : 'Finish',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
