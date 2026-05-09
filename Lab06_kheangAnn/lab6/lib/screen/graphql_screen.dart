import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

const String getCharacters = r'''
  query GetCharacters($page: Int!) {
    characters(page: $page) {
      info {
        count
        pages
        next
      }
      results {
        id
        name
        status
        species
        image
      }
    }
  }
''';

class GraphQLScreen extends StatefulWidget {
  const GraphQLScreen({super.key});

  @override
  State<GraphQLScreen> createState() => _GraphQLScreenState();
}

class _GraphQLScreenState extends State<GraphQLScreen> {
  int _currentPage = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick & Morty Characters'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Page $_currentPage',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Query(
        options: QueryOptions(
          document: gql(getCharacters),
          variables: {
            'page': _currentPage,
          },
        ),
        builder: (QueryResult result, {VoidCallback? refetch, FetchMore? fetchMore}) {
          if (result.hasException) {
            return Center(child: Text(result.exception.toString()));
          }

          if (result.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final characters = result.data?['characters']['results'] as List<dynamic>?;

          if (characters == null || characters.isEmpty) {
            return const Center(child: Text('No characters found'));
          }

          return ListView.builder(
            itemCount: characters.length,
            itemBuilder: (context, index) {
              final character = characters[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(character['image']),
                ),
                title: Text(character['name']),
                subtitle: Text('${character['status']} · ${character['species']}'),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Query(
        options: QueryOptions(
          document: gql(getCharacters),
          variables: {
            'page': _currentPage,
          },
        ),
        builder: (QueryResult result, {VoidCallback? refetch, FetchMore? fetchMore}) {
          final info = result.data?['characters']['info'];
          final bool hasNextPage = info?['next'] != null;

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _currentPage > 1
                      ? () {
                          setState(() {
                            _currentPage--;
                          });
                        }
                      : null,
                  child: const Text('Previous Page'),
                ),
                ElevatedButton(
                  onPressed: hasNextPage
                      ? () {
                          setState(() {
                            _currentPage++;
                          });
                        }
                      : null,
                  child: const Text('Next Page'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
