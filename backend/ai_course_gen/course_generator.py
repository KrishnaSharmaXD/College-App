# backend/ai_course_gen/course_generator.py
import os
import json
import time
import re
from datetime import datetime
from langchain_groq import ChatGroq
from langchain_core.messages import SystemMessage, HumanMessage
from concurrent.futures import ThreadPoolExecutor, as_completed
from .curriculum_models import Curriculum

# Get Groq API key from environment
GROQ_API_KEY = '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'


class CourseGeneratorAI:
    """AI-powered course curriculum generator with Phase 1, 2, and 3 support"""
    
    def __init__(self):
        """Initialize the AI Course Generator"""
        try:
            # self.llm = ChatGroq(
            #     api_key=GROQ_API_KEY,
            #     model='moonshotai/kimi-k2-instruct-0905',
            #     temperature=0.2
            # )
            self.llm = ChatGroq(
                api_key=GROQ_API_KEY,
                model='meta-llama/llama-4-scout-17b-16e-instruct',
                temperature=0.2
            )
            self.llm2 = ChatGroq(
                api_key=GROQ_API_KEY,
                model='meta-llama/llama-4-scout-17b-16e-instruct',
                temperature=0.2
            )
            # Fast validator LLM
            self.validator_llm = ChatGroq(
                api_key=GROQ_API_KEY,
                model='llama-3.1-8b-instant',
                temperature=0.1
            )
            self.course_llm = self.llm.with_structured_output(Curriculum)
            
            self.phase1_prompt = '''
You are an expert course designer. Based on the learner's request, generate a structured course curriculum with the following structure:

At the course level, include:
- A clear, engaging course title
- A concise course description (2-3 sentences)
- An estimated total course duration (e.g., "6 weeks", "2 months")
- The overall difficulty level (beginner, intermediate, or advanced)

At the unit level, include:
- A unit title indicating what will be learned
- A brief unit description (1-2 sentences)
- The time estimate for the unit (e.g., "1 week", "2-3 days")
- The unit's difficulty level (beginner, intermediate, or advanced)

At the topic level, include:
- A specific topic title
- A short topic description of what will be learned or achieved

Guidelines:
- Limit the course to 4-8 units for effective coverage
- Each unit should have 3-6 topics
- Ensure a logical flow, progressing from basic to advanced concepts
- Focus on practical, hands-on learning with real-world examples
- Tailor depth based on the learner's goal (assume beginner unless specified)

Organize the curriculum logically so the learner builds skills step by step. Do not use Markdown format.

Return only the structured curriculum.
'''

            self.phase2_prompt = '''You are an expert course designer.

You previously generated a course curriculum based on a learner's request. The learner has now provided feedback or suggestions to improve the course.

Your task is to revise the curriculum accordingly. You may:
- Add new units or topics based on feedback
- Remove units or topics that don't fit the learner's needs
- Modify difficulty levels, durations, or descriptions
- Reorganize the structure for better flow and progression
- Focus more on specific areas mentioned in feedback
- Adjust the scope to match learner preferences better
- Change the depth or breadth of coverage

Guidelines:
- Keep the revised curriculum well-structured and progressive
- Maintain coherence between units and topics
- Ensure smooth transitions and logical ordering
- Balance breadth and depth based on feedback
- Keep realistic timeframes and difficulty levels
- Make sure the course remains practical and achievable
- Don't use Markdown format 

Use the original request for context, the previous curriculum as your starting point, and the feedback to guide your changes.

Return ONLY the revised structured curriculum.'''
            
            print("✅ Course Generator AI initialized successfully")
        except Exception as e:
            print(f"❌ Error initializing Course Generator: {e}")
            raise e
    
    def validate_course_input_basic(self, user_query: str) -> tuple[bool, str]:
        """Basic regex validation (fast, free)"""
        user_query = user_query.strip()
        
        # Length checks
        if len(user_query) < 3:
            return False, "Please provide a more detailed course description (at least 3 characters)"
        
        if len(user_query) > 500:
            return False, "Description is too long (maximum 500 characters)"
        
        # Must contain letters
        if not any(c.isalpha() for c in user_query):
            return False, "Please use words to describe your course"
        
        # Check if it's a question
        question_patterns = [
            r'\bhow are you\b', r'\bhow\'?re you\b', r'\bwhat\'?s up\b',
            r'\bhello\b', r'\bhi\b', r'\bhey\b', r'\bwho are you\b'
        ]
        
        query_lower = user_query.lower()
        for pattern in question_patterns:
            if re.search(pattern, query_lower):
                return False, "Please describe a specific skill or topic you want to learn (e.g., 'Learn Python programming')"
        
        # Check if starts with question word
        question_words = ['who', 'what', 'where', 'when', 'why', 'how', 'is', 'are', 'can', 'could', 'would', 'should']
        first_word = user_query.split()[0].lower().rstrip('?,!')
        
        if first_word in question_words:
            return False, "Please describe what you want to learn, not ask a question. Example: 'Web development with React'"
        
        return True, ""
    
    def validate_and_refine_query(self, user_query: str) -> dict:
        """AI validation and refinement (optional, uses cheap model)"""
        
        validation_prompt = f"""You are a course query validator and refiner.

Analyze this user input for a course generation system: "{user_query}"

Tasks:
1. Determine if this is a valid course topic (not a question, greeting, or nonsense)
2. If valid, refine it into a clear, specific learning goal
3. If invalid, explain why

Valid examples:
- "python" → "Learn Python programming from basics to advanced"
- "web dev" → "Master web development with HTML, CSS, and JavaScript"
- "guitar beginner" → "Learn guitar for complete beginners"

Invalid examples:
- "how are you?" → conversational question, not a course topic
- "hello" → greeting, not a learning goal
- "asdfgh" → nonsense text

Respond ONLY with valid JSON in this exact format:
{{
  "is_valid": true,
  "refined_query": "Learn Python programming from basics to advanced",
  "reason": "Valid learning topic, refined for clarity"
}}

IMPORTANT: Return ONLY the JSON, no other text."""

        try:
            print(f"🔍 Validating query with AI...")
            response = self.validator_llm.invoke([HumanMessage(content=validation_prompt)])
            content = response.content.strip()
            
            # Remove markdown formatting if present
            if content.startswith('```'):
                content = content[7:]
            elif content.startswith('```'):
                content = content[3:]
            if content.endswith('```'):
                content = content[:-3]
            content = content.strip()
            
            result = json.loads(content)
            
            return {
                "is_valid": result.get("is_valid", False),
                "refined_query": result.get("refined_query", user_query),
                "message": result.get("reason", "")
            }
            
        except Exception as e:
            print(f"⚠️ Validation LLM failed, falling back to original: {e}")
            # Fallback: accept the query as-is
            return {
                "is_valid": True,
                "refined_query": user_query,
                "message": "Validation skipped due to error"
            }
    
    def generate_curriculum_phase1(self, user_query: str, enable_ai_validation: bool = True) -> dict:
        """Phase 1: Generate structured curriculum with optional AI validation
        
        Returns: {
            "curriculum": Curriculum object,
            "original_query": str,
            "refined_query": str,
            "was_refined": bool
        }
        """
        # Step 1: Basic validation (always run)
        is_valid_basic, error_msg = self.validate_course_input_basic(user_query)
        if not is_valid_basic:
            raise Exception(error_msg)
        
        # Step 2: AI validation + refinement (optional)
        final_query = user_query
        was_refined = False
        
        if enable_ai_validation:
            validation_result = self.validate_and_refine_query(user_query)
            
            if not validation_result["is_valid"]:
                raise Exception(f"Invalid course topic: {validation_result['message']}")
            
            final_query = validation_result["refined_query"]
            was_refined = (final_query != user_query)
            
            if was_refined:
                print(f"✨ Query refined: '{user_query}' → '{final_query}'")
        
        # Step 3: Generate curriculum with refined query
        max_attempts = 3
        retry_delay = 2
        
        for attempt in range(max_attempts):
            try:
                messages = [
                    SystemMessage(content=self.phase1_prompt),
                    HumanMessage(content=f"Create a comprehensive course for: {final_query}")
                ]
                
                print(f"🚀 Phase 1: Generating curriculum for: {final_query} (Attempt {attempt + 1}/{max_attempts})")
                curriculum = self.course_llm.invoke(messages)
                print(f"✅ Phase 1 Complete: Generated '{curriculum.course_title}'")
                
                return {
                    "curriculum": curriculum,
                    "original_query": user_query,
                    "refined_query": final_query,
                    "was_refined": was_refined
                }
                
            except Exception as e:
                error_message = str(e).lower()
                
                is_retryable = any(keyword in error_message for keyword in [
                    'tool_use_failed', 'function call', 'rate_limit', 'timeout',
                    'connection', '429', '500', '502', '503'
                ])
                
                if is_retryable and attempt < max_attempts - 1:
                    wait_time = retry_delay * (attempt + 1)
                    print(f"⚠️  Retryable error on attempt {attempt + 1}: {str(e)[:100]}")
                    print(f"⏳ Waiting {wait_time}s before retry...")
                    time.sleep(wait_time)
                    continue
                else:
                    print(f"❌ Phase 1 Error after {attempt + 1} attempt(s): {e}")
                    
                    if 'rate_limit' in error_message:
                        raise Exception("Our AI service is currently busy. Please try again in a moment.")
                    elif 'timeout' in error_message or 'connection' in error_message:
                        raise Exception("Connection issue with AI service. Please check your internet and try again.")
                    else:
                        raise Exception(f"Failed to generate curriculum. Please try again or rephrase your request.")
        
        raise Exception("Failed to generate curriculum after multiple attempts. Please try again later.")
    
    def regenerate_with_feedback(self, 
                                  original_query: str,
                                  current_curriculum: dict,
                                  user_feedback: str) -> Curriculum:
        """Phase 2: Regenerate curriculum with retry logic"""
        max_attempts = 3
        retry_delay = 2
        
        for attempt in range(max_attempts):
            try:
                print(f"🔄 Phase 2: Revising curriculum (Attempt {attempt + 1}/{max_attempts})")
                print(f"   Original query: {original_query}")
                print(f"   Feedback: {user_feedback}")
                
                curriculum_json = json.dumps(current_curriculum, indent=2)
                
                revision_message = f"""
Original request:
{original_query}

Previous curriculum:
{curriculum_json}

User feedback:
{user_feedback}

Please generate a revised curriculum that addresses the feedback while maintaining quality and structure.
"""
                
                messages = [
                    SystemMessage(content=self.phase2_prompt),
                    HumanMessage(content=revision_message)
                ]
                
                print("   🤖 Invoking LLM for revision...")
                revised_curriculum = self.course_llm.invoke(messages)
                
                print(f"✅ Phase 2 Complete: Revised curriculum generated")
                print(f"   New title: {revised_curriculum.course_title}")
                print(f"   Units: {len(revised_curriculum.units)}")
                
                return revised_curriculum
                
            except Exception as e:
                error_message = str(e).lower()
                
                is_retryable = any(keyword in error_message for keyword in [
                    'tool_use_failed', 'function call', 'rate_limit', 'timeout', 
                    'connection', '429', '500', '502', '503'
                ])
                
                if is_retryable and attempt < max_attempts - 1:
                    wait_time = retry_delay * (attempt + 1)
                    print(f"⚠️  Retryable error on attempt {attempt + 1}: {str(e)[:100]}")
                    print(f"⏳ Waiting {wait_time}s before retry...")
                    time.sleep(wait_time)
                    continue
                else:
                    print(f"❌ Phase 2 Error after {attempt + 1} attempt(s): {e}")
                    
                    if 'rate_limit' in error_message:
                        raise Exception("AI service is busy. Please wait a moment and try again.")
                    elif 'timeout' in error_message or 'connection' in error_message:
                        raise Exception("Connection issue. Please check your internet and try again.")
                    else:
                        raise Exception("Failed to revise curriculum. Please try again.")
        
        raise Exception("Failed to revise curriculum after multiple attempts. Please try again later.")
    
    def validate_curriculum(self, curriculum) -> bool:
        """Validate that curriculum has proper structure"""
        try:
            if isinstance(curriculum, dict):
                has_title = 'course_title' in curriculum and curriculum['course_title']
                has_units = 'units' in curriculum and len(curriculum['units']) > 0
                
                if has_units:
                    for unit in curriculum['units']:
                        if 'topics' not in unit or len(unit['topics']) == 0:
                            return False
            else:
                has_title = hasattr(curriculum, 'course_title') and curriculum.course_title
                has_units = hasattr(curriculum, 'units') and len(curriculum.units) > 0
                
                if has_units:
                    for unit in curriculum.units:
                        if not hasattr(unit, 'topics') or len(unit.topics) == 0:
                            return False
            
            return has_title and has_units
            
        except Exception as e:
            print(f"❌ Validation Error: {e}")
            return False
    
    def generate_topic_notes(self, topic_title: str, topic_description: str, unit_context: str = "") -> str:
        """Phase 3: Generate detailed notes for a specific topic"""
        
        notes_prompt = f"""You are an expert teacher and content writer.

Write detailed, beginner-friendly notes for the following topic.

**Guidelines:**
- Use **Markdown** formatting (headings, bold, italics, code blocks, lists where relevant)
- Explain concepts clearly in full paragraphs (no bullet-point dumps)
- Include practical examples and code snippets (if applicable)
- Add helpful tips and common pitfalls to avoid
- Write for a complete beginner audience, keeping language simple and engaging
- Structure: Introduction → Core Concepts → Examples → Summary
- Title the note with the topic title as a Markdown H1 heading

{f"Unit Context: {unit_context}" if unit_context else ""}

**Topic:** {topic_title}

**Description:** {topic_description}

Generate comprehensive, easy-to-understand notes now:"""
        
        try:
            print(f"   📝 Generating notes for: {topic_title}")
            
            response = self.llm2.invoke([HumanMessage(content=notes_prompt)])
            notes = response.content
            
            print(f"   ✅ Generated {len(notes)} characters of notes")
            return notes
            
        except Exception as e:
            print(f"   ❌ Error generating notes for '{topic_title}': {e}")
            return f"# {topic_title}\n\n{topic_description}\n\n*Notes generation failed. Please try again.*"
    
    def _generate_single_note(self, task_data: dict) -> dict:
        """Helper method to generate a single note (used for parallel processing)"""
        try:
            notes = self.generate_topic_notes(
                topic_title=task_data["topic_title"],
                topic_description=task_data["topic_description"],
                unit_context=task_data["unit_context"]
            )
            
            return {
                "unit_title": task_data["unit_title"],
                "topic_title": task_data["topic_title"],
                "notes": notes,
                "success": True
            }
        except Exception as e:
            print(f"   ❌ Parallel generation error for '{task_data['topic_title']}': {e}")
            return {
                "unit_title": task_data["unit_title"],
                "topic_title": task_data["topic_title"],
                "notes": f"# {task_data['topic_title']}\n\nGeneration failed.",
                "success": False
            }
    
    def generate_all_notes(self, curriculum: Curriculum) -> list:
        """
        Generate notes for all topics using parallel processing (5 at a time)
        This reduces generation time from ~5 minutes to ~1-2 minutes
        """
        all_notes = []
        total_topics = sum(len(unit.topics) for unit in curriculum.units)
        
        print(f"🎓 Starting PARALLEL generation for {total_topics} topics...")
        print(f"⚡ Using 5 concurrent workers for faster processing")
        
        # Prepare all tasks
        tasks = []
        for unit in curriculum.units:
            for topic in unit.topics:
                tasks.append({
                    "unit_title": unit.title,
                    "topic_title": topic.title,
                    "topic_description": topic.description,
                    "unit_context": f"{unit.title} - {unit.description}"
                })
        
        # Process in batches of 5 for better performance
        batch_size = 5
        completed = 0
        
        for i in range(0, len(tasks), batch_size):
            batch = tasks[i:i+batch_size]
            batch_num = (i // batch_size) + 1
            total_batches = (len(tasks) - 1) // batch_size + 1
            
            print(f"\n📦 Processing batch {batch_num}/{total_batches} ({len(batch)} topics)")
            
            # Use ThreadPoolExecutor for parallel API calls
            with ThreadPoolExecutor(max_workers=5) as executor:
                # Submit all tasks in the batch
                future_to_task = {
                    executor.submit(self._generate_single_note, task): task 
                    for task in batch
                }
                
                # Collect results as they complete
                for future in as_completed(future_to_task):
                    result = future.result()
                    all_notes.append(result)
                    completed += 1
                    print(f"   ✅ Progress: {completed}/{total_topics} topics completed")
        
        print(f"\n✅ PARALLEL GENERATION COMPLETE! Total: {len(all_notes)} topics")
        print(f"⚡ Generated {total_topics} topics using parallel processing")
        
        return all_notes


# Singleton pattern
_course_generator_instance = None


def get_course_generator() -> CourseGeneratorAI:
    """Get the global course generator instance (Singleton pattern)"""
    global _course_generator_instance
    if _course_generator_instance is None:
        _course_generator_instance = CourseGeneratorAI()
    return _course_generator_instance
