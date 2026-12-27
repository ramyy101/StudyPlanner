part of 'main.dart';

double progress(int done, int total) => total == 0 ? 0 : done / total;

class ScheduleBoard extends StatefulWidget {
  final List<String> titles;
  final List<bool> checked;
  final List<DateTime> dates;
  final void Function(int, bool) onCheck;
  final void Function(int) onDelete;
  final VoidCallback onAdd, onExit;
  const ScheduleBoard({
    super.key,
    required this.titles,
    required this.checked,
    required this.dates,
    required this.onCheck,
    required this.onDelete,
    required this.onAdd,
    required this.onExit,
  });
  @override
  State<ScheduleBoard> createState() => _Board();
}

class _Board extends State<ScheduleBoard> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final done = widget.checked.where((v) => v).length,
        total = widget.titles.length;
    final ratio = progress(done, total);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 10, 16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Study planner',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 27),
                ),
              ),
              IconButton(
                onPressed: widget.onExit,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xff443596),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your progress',
                            style: TextStyle(
                              color: Color(0xffd8d1ff),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            '$done of $total completed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox.square(
                      dimension: 76,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CircularProgressIndicator(
                              value: ratio,
                              color: const Color(0xffabf5cc),
                              backgroundColor: Colors.white24,
                              strokeWidth: 7,
                            ),
                          ),
                          Text(
                            '${(ratio * 100).round()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(3, 23, 0, 14),
                child: Text(
                  page == 0 ? 'Scheduled tasks' : 'Completed tasks',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (total == 0 || (page == 1 && done == 0))
                Text(
                  page == 0
                      ? 'Add a task to get started.'
                      : 'No completed tasks yet.',
                ),
              for (int i = 0; i < total; i++)
                if (page == 0 || widget.checked[i])
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: CheckboxListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      value: widget.checked[i],
                      title: Text(
                        widget.titles[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: widget.checked[i]
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(widget.dates[i]),
                      ),
                      onChanged: (v) => widget.onCheck(i, v!),
                      secondary: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.blueGrey,
                        ),
                        onPressed: () => widget.onDelete(i),
                      ),
                    ),
                  ),
              if (page == 0)
                FilledButton.icon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add task'),
                ),
              const SizedBox(height: 18),
            ],
          ),
        ),
        NavigationBar(
          selectedIndex: page,
          onDestinationSelected: (i) => setState(() => page = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calendar_month),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights),
              label: 'Progress',
            ),
          ],
        ),
      ],
    );
  }
}
