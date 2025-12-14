defmodule Extutor.Prompts.Generators.EctoPractice do
  @moduledoc """
  Generates Ecto practice prompts with schema definitions and seed data.
  Prompts run against an in-memory SQLite sandbox database.
  """

  def generate("easy"), do: Enum.random(easy_prompts())
  def generate("medium"), do: Enum.random(medium_prompts())
  def generate("hard"), do: Enum.random(hard_prompts())

  defp easy_prompts do
    [
      repo_all_prompt(),
      repo_get_prompt(),
      repo_insert_prompt(),
      count_records_prompt(),
      select_field_prompt()
    ]
  end

  defp medium_prompts do
    [
      where_clause_prompt(),
      order_by_prompt(),
      preload_association_prompt(),
      update_record_prompt(),
      filter_and_count_prompt()
    ]
  end

  defp hard_prompts do
    [
      join_query_prompt(),
      aggregate_group_prompt(),
      subquery_prompt(),
      complex_filter_prompt(),
      upsert_prompt(),
      left_join_prompt(),
      inner_join_orders_prompt(),
      multi_table_join_prompt(),
      nested_subquery_prompt(),
      left_join_count_prompt()
    ]
  end

  defp repo_all_prompt do
    users = generate_users(Enum.random(3..5))

    %{
      "description" => "Fetch all users from the database.",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => inspect(users),
      "hint" => "Use Repo.all(User) to fetch all records from the users table.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Changeset"]
    }
  end

  defp repo_get_prompt do
    users = generate_users(Enum.random(3..5))
    target_id = Enum.random(1..length(users))
    target_user = Enum.find(users, &(&1.id == target_id))

    %{
      "description" => "Fetch the user with id #{target_id}.",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => inspect(target_user),
      "hint" => "Use Repo.get(User, #{target_id}) to fetch a single record by primary key.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Changeset"]
    }
  end

  defp repo_insert_prompt do
    name = Enum.random(~w(Alice Bob Charlie Diana Eve))
    email = "#{String.downcase(name)}@example.com"
    age = Enum.random(20..45)

    %{
      "description" =>
        "Insert a new user with name \"#{name}\", email \"#{email}\", and age #{age}.",
      "input" => "# Insert a user with the specified attributes",
      "expected_output" => "{:ok, %User{name: \"#{name}\", email: \"#{email}\", age: #{age}}}",
      "hint" =>
        "Use Repo.insert(%User{name: ..., email: ..., age: ...}) or create a changeset first.",
      "evaluator" => "ecto_insert",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => []}
      },
      "expected_fields" => %{"name" => name, "email" => email, "age" => age},
      "available_modules" => ["Repo", "User", "Ecto.Changeset"]
    }
  end

  defp count_records_prompt do
    users = generate_users(Enum.random(4..8))
    expected = length(users)

    %{
      "description" => "Count the total number of users in the database.",
      "input" => "# Users table contains #{length(users)} records",
      "expected_output" => inspect(expected),
      "hint" =>
        "Use Repo.aggregate(User, :count) or Repo.all(from u in User, select: count(u.id)).",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp select_field_prompt do
    users = generate_users(Enum.random(3..5))
    expected = Enum.map(users, & &1.name)

    %{
      "description" => "Select only the names of all users.",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => inspect(expected),
      "hint" => "Use a query with select: u.name or Enum.map after Repo.all.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp where_clause_prompt do
    users = generate_users(Enum.random(5..8))
    age_threshold = Enum.random(25..35)
    expected = Enum.filter(users, &(&1.age >= age_threshold))

    %{
      "description" => "Fetch all users who are #{age_threshold} years or older.",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => inspect(expected),
      "hint" => "Use from(u in User, where: u.age >= ^#{age_threshold}) |> Repo.all().",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp order_by_prompt do
    users = generate_users(Enum.random(4..6))
    expected = Enum.sort_by(users, & &1.age)

    %{
      "description" => "Fetch all users ordered by age in ascending order.",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => inspect(expected),
      "hint" => "Use from(u in User, order_by: u.age) |> Repo.all().",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp preload_association_prompt do
    users = generate_users(2)
    posts = generate_posts(users, 2)

    expected_structure = "Users with their posts preloaded"

    %{
      "description" => "Fetch all users with their posts preloaded.",
      "input" => "# Database has users and posts tables with has_many/belongs_to relationship",
      "expected_output" => expected_structure,
      "hint" => "Use Repo.all(User) |> Repo.preload(:posts) or include preload in the query.",
      "evaluator" => "ecto_preload",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp update_record_prompt do
    users = generate_users(Enum.random(3..5))
    target_id = Enum.random(1..length(users))
    new_name = Enum.random(~w(Updated_Alice Updated_Bob Updated_Charlie))

    %{
      "description" => "Update the user with id #{target_id} to have the name \"#{new_name}\".",
      "input" => "# Users table contains: #{inspect(users)}",
      "expected_output" => "{:ok, %User{id: #{target_id}, name: \"#{new_name}\", ...}}",
      "hint" => "Fetch the user with Repo.get, create a changeset, then Repo.update.",
      "evaluator" => "ecto_update",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "expected_updates" => %{"id" => target_id, "name" => new_name},
      "available_modules" => ["Repo", "User", "Ecto.Changeset"]
    }
  end

  defp filter_and_count_prompt do
    users = generate_users(Enum.random(6..10))
    status = Enum.random(~w(active inactive))
    users_with_status = Enum.map(users, &Map.put(&1, :status, Enum.random(~w(active inactive))))
    expected = Enum.count(users_with_status, &(&1.status == status))

    %{
      "description" => "Count the number of users with status \"#{status}\".",
      "input" => "# Users table with status field: #{inspect(users_with_status)}",
      "expected_output" => inspect(expected),
      "hint" => "Use from(u in User, where: u.status == ^\"#{status}\", select: count(u.id)).",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_with_status_schema()],
        "seed_data" => %{"users" => users_with_status}
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp join_query_prompt do
    users = generate_users(3)
    posts = generate_posts(users, 2)

    expected =
      Enum.map(posts, fn post ->
        user = Enum.find(users, &(&1.id == post.user_id))
        %{post_title: post.title, author_name: user.name}
      end)

    %{
      "description" => "Fetch all posts with their author's name using a join.",
      "input" => "# Users: #{inspect(users)}\n# Posts: #{inspect(posts)}",
      "expected_output" => inspect(expected),
      "hint" => "Use from(p in Post, join: u in User, on: p.user_id == u.id, select: ...).",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp aggregate_group_prompt do
    users = generate_users(4)
    posts = generate_posts(users, Enum.random(2..4))

    expected =
      posts
      |> Enum.group_by(& &1.user_id)
      |> Enum.map(fn {user_id, user_posts} ->
        %{user_id: user_id, post_count: length(user_posts)}
      end)

    %{
      "description" => "Count the number of posts per user, grouped by user_id.",
      "input" => "# Posts: #{inspect(posts)}",
      "expected_output" => inspect(expected),
      "hint" => "Use group_by with count aggregation in the select clause.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp subquery_prompt do
    users = generate_users(5)
    posts = generate_posts(users, Enum.random(1..3))
    users_with_posts = posts |> Enum.map(& &1.user_id) |> Enum.uniq()
    expected = Enum.filter(users, &(&1.id in users_with_posts))

    %{
      "description" => "Fetch all users who have at least one post (using a subquery).",
      "input" => "# Users: #{inspect(users)}\n# Posts: #{inspect(posts)}",
      "expected_output" => inspect(expected),
      "hint" => "Use a subquery to get user_ids from posts, then filter users by that subquery.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp complex_filter_prompt do
    users = generate_users(Enum.random(8..12))
    age_min = Enum.random(25..30)
    age_max = age_min + Enum.random(10..15)
    name_starts = Enum.random(~w(A B C))

    expected =
      Enum.filter(users, fn user ->
        user.age >= age_min and user.age <= age_max and
          String.starts_with?(user.name, name_starts)
      end)

    %{
      "description" =>
        "Find users aged #{age_min}-#{age_max} whose name starts with '#{name_starts}'.",
      "input" => "# Users: #{inspect(users)}",
      "expected_output" => inspect(expected),
      "hint" =>
        "Combine multiple where clauses with and/or, use ilike or like for pattern matching.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "filter_params" => %{
        "age_min" => age_min,
        "age_max" => age_max,
        "name_starts" => name_starts
      },
      "available_modules" => ["Repo", "User", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp upsert_prompt do
    users = generate_users(3)
    existing_email = hd(users).email
    new_age = Enum.random(50..60)

    %{
      "description" =>
        "Insert or update: If user with email \"#{existing_email}\" exists, update their age to #{new_age}. Otherwise insert a new user.",
      "input" => "# Existing users: #{inspect(users)}",
      "expected_output" => "User with email \"#{existing_email}\" now has age #{new_age}",
      "hint" => "Use Repo.insert with on_conflict and conflict_target options.",
      "evaluator" => "ecto_upsert",
      "schema_setup" => %{
        "tables" => [user_table_schema()],
        "seed_data" => %{"users" => users}
      },
      "upsert_params" => %{"email" => existing_email, "age" => new_age},
      "available_modules" => ["Repo", "User", "Ecto.Changeset"]
    }
  end

  defp left_join_prompt do
    users = generate_users(4)
    posts = generate_posts(Enum.take(users, 2), 1)

    expected =
      Enum.map(users, fn user ->
        post = Enum.find(posts, &(&1.user_id == user.id))
        %{user_name: user.name, post_title: if(post, do: post.title, else: nil)}
      end)

    %{
      "description" =>
        "Use a LEFT JOIN to get all users with their post title (nil if no post).",
      "input" => "# Users: #{inspect(users)}\n# Posts: #{inspect(posts)}\n# Note: Not all users have posts",
      "expected_output" => inspect(expected),
      "hint" =>
        "Use left_join in Ecto.Query: from u in User, left_join: p in Post, on: p.user_id == u.id",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp inner_join_orders_prompt do
    users = generate_users(3)
    orders = generate_orders(users, 2)

    completed_orders =
      orders
      |> Enum.filter(&(&1.status == "completed"))
      |> Enum.map(fn order ->
        user = Enum.find(users, &(&1.id == order.user_id))
        %{user_name: user.name, order_total: order.total}
      end)

    %{
      "description" => "Find all completed orders with the user's name using INNER JOIN.",
      "input" => "# Users: #{inspect(users)}\n# Orders: #{inspect(orders)}",
      "expected_output" => inspect(completed_orders),
      "hint" =>
        "Use join with a where clause: from o in Order, join: u in User, on: o.user_id == u.id, where: o.status == \"completed\"",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), order_table_schema()],
        "seed_data" => %{"users" => users, "orders" => orders}
      },
      "available_modules" => ["Repo", "User", "Order", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp multi_table_join_prompt do
    users = generate_users(3)
    posts = generate_posts(users, 1)
    comments = generate_comments(posts, users, 2)

    expected =
      comments
      |> Enum.map(fn comment ->
        post = Enum.find(posts, &(&1.id == comment.post_id))
        post_author = Enum.find(users, &(&1.id == post.user_id))
        commenter = Enum.find(users, &(&1.id == comment.user_id))

        %{
          comment_body: comment.body,
          post_title: post.title,
          post_author: post_author.name,
          commenter: commenter.name
        }
      end)

    %{
      "description" =>
        "Join comments with posts and users to get: comment body, post title, post author name, and commenter name.",
      "input" =>
        "# Users: #{inspect(users)}\n# Posts: #{inspect(posts)}\n# Comments: #{inspect(comments)}",
      "expected_output" => inspect(expected),
      "hint" =>
        "Chain multiple joins: from c in Comment, join: p in Post, join: author in User (for post author), join: commenter in User",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema(), comment_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts, "comments" => comments}
      },
      "available_modules" => [
        "Repo",
        "User",
        "Post",
        "Comment",
        "Ecto.Query",
        "Ecto.Changeset"
      ]
    }
  end

  defp nested_subquery_prompt do
    users = generate_users(5)
    orders = generate_orders(users, Enum.random(1..3))

    high_value_threshold = 20000

    high_spender_ids =
      orders
      |> Enum.group_by(& &1.user_id)
      |> Enum.filter(fn {_user_id, user_orders} ->
        Enum.sum(Enum.map(user_orders, & &1.total)) > high_value_threshold
      end)
      |> Enum.map(fn {user_id, _} -> user_id end)

    expected = Enum.filter(users, &(&1.id in high_spender_ids))

    %{
      "description" =>
        "Find users whose total order value exceeds #{high_value_threshold} using a subquery.",
      "input" => "# Users: #{inspect(users)}\n# Orders: #{inspect(orders)}",
      "expected_output" => inspect(expected),
      "hint" =>
        "Create a subquery that groups orders by user_id and sums totals, then use it in the main query with `subquery/1`.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), order_table_schema()],
        "seed_data" => %{"users" => users, "orders" => orders}
      },
      "available_modules" => ["Repo", "User", "Order", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp left_join_count_prompt do
    users = generate_users(4)
    posts = generate_posts(Enum.take(users, 3), Enum.random(1..3))

    expected =
      users
      |> Enum.map(fn user ->
        post_count = Enum.count(posts, &(&1.user_id == user.id))
        %{user_name: user.name, post_count: post_count}
      end)
      |> Enum.sort_by(& &1.post_count, :desc)

    %{
      "description" =>
        "Get each user's name and their post count (0 if none), sorted by post count descending.",
      "input" => "# Users: #{inspect(users)}\n# Posts: #{inspect(posts)}",
      "expected_output" => inspect(expected),
      "hint" =>
        "Use left_join with group_by and count. Remember to handle NULL counts as 0.",
      "evaluator" => "ecto",
      "schema_setup" => %{
        "tables" => [user_table_schema(), post_table_schema()],
        "seed_data" => %{"users" => users, "posts" => posts}
      },
      "available_modules" => ["Repo", "User", "Post", "Ecto.Query", "Ecto.Changeset"]
    }
  end

  defp generate_users(count) do
    names = ~w(Alice Bob Charlie Diana Eve Frank Grace Henry Ivy Jack)

    Enum.map(1..count, fn id ->
      name = Enum.at(names, rem(id - 1, length(names)))

      %{
        id: id,
        name: name,
        email: "#{String.downcase(name)}#{id}@example.com",
        age: Enum.random(20..50)
      }
    end)
  end

  defp generate_posts(users, posts_per_user) do
    titles = ~w(Introduction Tutorial Guide Overview Summary Analysis Review)

    users
    |> Enum.flat_map(fn user ->
      Enum.map(1..posts_per_user, fn i ->
        %{
          id: (user.id - 1) * posts_per_user + i,
          title: "#{Enum.random(titles)} #{i}",
          user_id: user.id
        }
      end)
    end)
  end

  defp user_table_schema do
    %{
      "name" => "users",
      "columns" => [
        %{"name" => "id", "type" => "integer", "primary_key" => true},
        %{"name" => "name", "type" => "string"},
        %{"name" => "email", "type" => "string"},
        %{"name" => "age", "type" => "integer"},
        %{"name" => "status", "type" => "string"}
      ]
    }
  end

  defp user_with_status_schema do
    %{
      "name" => "users",
      "columns" => [
        %{"name" => "id", "type" => "integer", "primary_key" => true},
        %{"name" => "name", "type" => "string"},
        %{"name" => "email", "type" => "string"},
        %{"name" => "age", "type" => "integer"},
        %{"name" => "status", "type" => "string"}
      ]
    }
  end

  defp post_table_schema do
    %{
      "name" => "posts",
      "columns" => [
        %{"name" => "id", "type" => "integer", "primary_key" => true},
        %{"name" => "title", "type" => "string"},
        %{"name" => "user_id", "type" => "integer", "references" => "users"}
      ]
    }
  end

  defp comment_table_schema do
    %{
      "name" => "comments",
      "columns" => [
        %{"name" => "id", "type" => "integer", "primary_key" => true},
        %{"name" => "body", "type" => "string"},
        %{"name" => "user_id", "type" => "integer", "references" => "users"},
        %{"name" => "post_id", "type" => "integer", "references" => "posts"}
      ]
    }
  end

  defp order_table_schema do
    %{
      "name" => "orders",
      "columns" => [
        %{"name" => "id", "type" => "integer", "primary_key" => true},
        %{"name" => "total", "type" => "integer"},
        %{"name" => "status", "type" => "string"},
        %{"name" => "user_id", "type" => "integer", "references" => "users"}
      ]
    }
  end

  defp generate_comments(posts, users, comments_per_post) do
    posts
    |> Enum.flat_map(fn post ->
      Enum.map(1..comments_per_post, fn i ->
        commenter = Enum.random(users)
        %{
          id: (post.id - 1) * comments_per_post + i,
          body: "Comment #{i} on post #{post.id}",
          user_id: commenter.id,
          post_id: post.id
        }
      end)
    end)
  end

  defp generate_orders(users, orders_per_user) do
    statuses = ~w(pending completed cancelled)

    users
    |> Enum.flat_map(fn user ->
      Enum.map(1..orders_per_user, fn i ->
        %{
          id: (user.id - 1) * orders_per_user + i,
          total: Enum.random(10..500) * 100,
          status: Enum.random(statuses),
          user_id: user.id
        }
      end)
    end)
  end
end
