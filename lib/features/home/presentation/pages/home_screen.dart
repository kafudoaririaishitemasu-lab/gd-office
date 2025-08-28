import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
        title: const Padding(
          padding: EdgeInsets.only(left: 10),
          child: Text(
            'GD',
            style: TextStyle(
              fontFamily: 'CustomFont',
              //fontStyle: FontStyle.italic
            ),
          ),
        ),
      ),
      floatingActionButton: const CreateButton(),
      body: MultiBlocListener(
          listeners: [
            BlocListener<TestResultBloc, TestResultState>(
              listener: (context, state) {
                if (state is TestResultFailure) {
                  showSnackBar(context, state.message);
                }
              },
            ),
            BlocListener<TestPaperBloc, TestPaperState>(
              listener: (context, state) {
                if (state is TestPaperFailure) {
                  showSnackBar(context, state.message);
                }
              },
            ),
          ],
          child: BlocBuilder<TestResultBloc, TestResultState>(
              builder: (context, testResultState) {
                return BlocBuilder<TestPaperBloc, TestPaperState>(
                    builder: (context, testPaperState) {
                      if (testResultState is TestResultLoading ||
                          testPaperState is TestPaperLoading) {
                        return const Loader();
                      }

                      if (testPaperState is TestPapersFetchSuccess &&
                          testResultState is TestResultFetchSuccess) {
                        final tests = testPaperState.testPapers;
                        final results = testResultState.results;
                        if (tests.isEmpty && results.isEmpty) {
                          return const Center(child: Text('No Content Available'));
                        }
                        List<dynamic> combinedList = [...tests, ...results];
                        final dateFormat = DateFormat('dd MMM yyyy');

                        combinedList.sort((a, b) {
                          DateTime dateA = dateFormat.parse(a.date);
                          DateTime dateB = dateFormat.parse(b.date);
                          return dateB.compareTo(dateA); // Latest to previous
                        });

                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListView(
                            children: [
                              if (combinedList.isNotEmpty) ...[
                                GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2, // Number of columns
                                      mainAxisSpacing: 10.0,
                                      crossAxisSpacing: 10.0,
                                      childAspectRatio:
                                      3 / 4, // Adjust this to control card shape
                                    ),
                                    itemCount: combinedList.length,
                                    itemBuilder: (context, index) {
                                      final item = combinedList[index];
                                      if(item is Test){
                                        return PdfCard(
                                          test:  item,
                                          onPressed: () {
                                            Navigate.pushNavigateTo(
                                                context, UpdateTestPage(test: item));
                                          },
                                        );
                                      }else{
                                        return PdfCard(
                                          result: item,
                                          onPressed: () {
                                            Navigate.pushNavigateTo(
                                                context, UpdateResultPage(result: item));
                                          },
                                        );
                                      }
                                    })
                              ],
                            ],
                          ),
                        );
                      }
                      return const Center(child: Text('No Content Available'));
                    });
              })),
    );
  }
}
