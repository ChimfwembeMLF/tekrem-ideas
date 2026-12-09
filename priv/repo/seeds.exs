# priv/repo/seeds.exs
# Run: mix run priv/repo/seeds.exs

alias TekremIdeas.Accounts
alias TekremIdeas.Ideas

# Create a demo user
{:ok, user} =
  Accounts.register_user(%{
    email: "demo@tekremideas.com",
    password: "password1234"
  })

IO.puts("Created demo user: #{user.email}")

# Seed some ideas
ideas = [
  %{
    "title" => "AI-powered code review assistant",
    "description" => "A tool that automatically reviews PRs and suggests improvements using LLMs.",
    "status" => "in_progress",
    "category" => "Developer Tools",
    "tags" => ["ai", "devtools", "saas"],
    "is_public" => true
  },
  %{
    "title" => "Offline-first expense tracker",
    "description" => "Mobile app for tracking expenses that works fully offline and syncs when connected.",
    "status" => "draft",
    "category" => "Mobile App",
    "tags" => ["fintech", "mobile", "offline"],
    "is_public" => true
  },
  %{
    "title" => "Open source recipe manager",
    "description" => "Self-hosted recipe manager with meal planning and shopping list features.",
    "status" => "draft",
    "category" => "Open Source",
    "tags" => ["food", "self-hosted"],
    "is_public" => false
  },
]

for attrs <- ideas do
  {:ok, idea} = Ideas.create_idea(user.id, attrs)
  IO.puts("Created idea: #{idea.title}")
end

IO.puts("Seed complete!")
