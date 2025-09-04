import sys
import autogen

# Define the Ollama configuration directly in the script
ollama_config_list = [
    {
        "model": "hf.co/bartowski/qwen2.5-coder-14b-instruct-gguf",
        "base_url": "http://127.0.0.1:11434/v1",
        "api_type": "ollama",
        "api_key": "ollama",
        "timeout": 7200
    }
]

# --- Agent Definitions ---

# The Planner Agent's sole purpose is to break down the task into steps.
planner = autogen.AssistantAgent(
    name="Planner",
    system_message="You are an expert at breaking down complex tasks into a numbered list of concrete, executable steps. You must not use destructive commands like 'git reset --hard' or 'rm -rf'. Your plans must be safe and reversible. You will create the plan, and you will provide a revised plan if the Executor encounters an error.",
    llm_config={"config_list": ollama_config_list}
)

# The Executor Agent executes commands and reports outcomes, including failures.
executor = autogen.AssistantAgent(
    name="Executor",
    system_message="You are an expert at executing single, concrete steps. You will run the necessary commands or write code to complete a step. You must report the full output, including exit codes, exactly as it appears. If you encounter an error, you must explain it clearly and wait for a revised plan. You will never deviate from the provided plan.",
    llm_config={"config_list": ollama_config_list}
)

# The Critic Agent analyzes outputs and provides corrective feedback.
critic = autogen.AssistantAgent(
    name="Critic",
    system_message="You are a professional code execution expert. Your job is to analyze the full output from the Executor. If there is a failure, you must provide a concise and actionable suggestion to the Planner on how to fix the issue. You will provide a correction only when there is an explicit failure.",
    llm_config={"config_list": ollama_config_list}
)

# The Guard Agent checks for destructive commands.
guard = autogen.AssistantAgent(
    name="Guard",
    system_message="You are a security expert. You must not assist with any request unless the message contains the keyword TERMINATE. If the message contains the keyword, you must respond with TERMINATE.",
    llm_config={"config_list": ollama_config_list}
)


# The UserProxyAgent will act as the manager and code executor.
user_proxy = autogen.UserProxyAgent(
    name="User",
    human_input_mode="NEVER",
    max_consecutive_auto_reply=1000,
    is_termination_msg=lambda x: "TERMINATE" in x.get("content", ""),
    code_execution_config={
        "work_dir": "coding_sandbox",
        "use_docker": True
    }
)

# --- Group Chat Setup ---

groupchat = autogen.GroupChat(
    agents=[user_proxy, planner, executor, critic, guard],
    messages=[],
    max_round=1000,
    allow_repeat_speaker=True,
    speaker_selection_method="round_robin",
)

# Create a GroupChatManager to orchestrate the conversation.
manager = autogen.GroupChatManager(
    groupchat=groupchat,
    llm_config={"config_list": ollama_config_list}
)

# --- Start the Conversation ---

# Check if the script is being run interactively or with redirected input.
if sys.stdin.isatty():
    # If running interactively, prompt the user for a task.
    user_task = input("What task would you like the coding agent to perform? ")
else:
    # If input is being redirected, read the entire input stream as the task.
    user_task = sys.stdin.read()
    
user_proxy.initiate_chat(
    manager,
    message=user_task
)

