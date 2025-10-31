chatbot = StudentChatbot(user_id=2)
answer = chatbot.chat("what is my score and my sem?")
print(answer['messages'][-1].content)
