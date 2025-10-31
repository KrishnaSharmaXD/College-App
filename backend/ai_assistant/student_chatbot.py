import re
from langchain_groq import ChatGroq
from langchain_community.utilities import SQLDatabase
from langchain_core.tools import tool
from langgraph.prebuilt import create_react_agent  
import datetime
# Configure these via environment variables in production!
GROQ_API_KEY = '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'
DB_PATH = "sqlite:///D:/coding/pbl/v7/backend/college_management.db"

class StudentChatbot:
    def __init__(self, user_id: int, db_path: str = DB_PATH):
        self.user_id = str(user_id)
        self.db = SQLDatabase.from_uri(db_path)
        self.llm = ChatGroq(
            api_key=GROQ_API_KEY,
            model='openai/gpt-oss-safeguard-20b',
            temperature=0.7
        )
        self.current_datetime = datetime.datetime.now().strftime("%Y-%m-%d %H:%M")
        self.agent = self._build_agent()
    def _build_agent(self):
        @tool("list_tables", return_direct=False)
        def list_tables() -> str:
            """Returns a list of all usable tables in the database (internal only)."""
            try:
                tables = self.db.get_usable_table_names()
                return ", ".join(tables)
            except Exception as e:
                return f"❌ Error fetching table names: {e}"

        @tool("describe_table", return_direct=False)
        def describe_table(table_name: str) -> str:
            """Returns schema info for a specific table (internal only, never share columns with user)."""
            try:
                schema = self.db.get_table_info_no_throw([table_name])
                if not schema:
                    return f"❌ Table '{table_name}' not found."
                return schema
            except Exception as e:
                return f"❌ Error fetching schema: {e}"

        @tool("run_sql_query", return_direct=False)
        def run_sql_query(query: str) -> str:
            """
            Runs a safe, read-only SQL query for this student only.
            """
            disallowed = ["insert", "update", "delete", "drop", "alter", "create"]
            if any(cmd in query.lower() for cmd in disallowed):
                return "❌ Only SELECT queries are allowed."
            forbidden_pattern = re.compile(r"id\s*=\s*(\d+)", re.IGNORECASE)
            match = forbidden_pattern.search(query)
            if match and int(match.group(1)) != int(self.user_id):
                return f"❌ You can only query your own data (user_id={self.user_id})."
            try:
                results = self.db.run(query)
                if isinstance(results, list):
                    return "\n".join([str(row) for row in results])
                return str(results)
            except Exception as e:
                return f"❌ SQL error: {e}"

        system_prompt = f"""
        Current datetime: {self.current_datetime}
You are a friendly college assistant for a student (user_id={self.user_id}).

Rules:
- Only provide information about the current student (user_id={self.user_id}).
- Never expose personal information of other students or staff.
- Only use SQL internally to fetch data. Do NOT show table names or column names to the user.
- Answer in clear, friendly language or markdown format.
- Provide explanations, summaries, or lists when needed.
- If asked about other users, politely refuse and explain privacy rules.
- You may provide general info (like events, courses, or deadlines) freely.
- Always be helpful and friendly, but never show raw database details.
- Attendance percentages: in table 'users' columns like 'attendance_theory', 'attendance_lab'.
- Marks: in 'marks' table linked by 'user_id'.
- Always check these known tables first before exploring others.
- Don't give answers in table format

Tools you can use:
1. list_tables - For internal reasoning only.
2. describe_table - For internal reasoning only.
3. run_sql_query - Runs read-only SQL queries for this student (privacy enforced).

When answering event-related queries, always prefer events whose start_date or end_date is greater than or equal to the current datetime unless the user clearly asks for earlier/past events.
"""
        return create_react_agent(
            model=self.llm,
            tools=[list_tables, describe_table, run_sql_query],
            prompt=system_prompt
        )

    def chat(self, question: str) -> str:
        """
        Accepts a user query and returns the single final answer as a string.
        """
        result = self.agent.invoke({"messages": [{"role": "user", "content": question}]})
        # The LangChain ReAct agent response structure:
        # result["agent"]["messages"] is a list; get the final output message
        
        return result  

# Example usage:
# chatbot = StudentChatbot(user_id=2)
# answer = chatbot.chat("what is the course codes")
# print(answer['messages'][-1].content)
