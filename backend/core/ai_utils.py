from langchain_groq import ChatGroq
from langchain_core.messages import SystemMessage, HumanMessage
from pydantic import BaseModel, Field
from typing import List
from datetime import datetime

api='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'

llm=ChatGroq(api_key=api,model='meta-llama/llama-4-maverick-17b-128e-instruct',temperature=0.7)

class ResumeAnalysisOutput(BaseModel):
    overall_score: float = Field(description="Overall resume score out of 10", ge=1.0, le=10.0)
    ats_score: int = Field(description="ATS compatibility score out of 100", ge=0, le=100)
    key_suggestions: List[str] = Field(description="List of 4-6 actionable suggestions", min_items=4, max_items=6)
    rewritten_summary: str = Field(description="Improved professional summary, 2-3 sentences")
    improved_bullet_points: List[str] = Field(description="List of 4-6 improved bullet points", min_items=4, max_items=6)
    skills_to_add: List[str] = Field(description="List of 5-7 relevant skills", min_items=5, max_items=7)
    strengths: List[str] = Field(description="List of 3-4 current strengths", min_items=3, max_items=4)
    areas_for_improvement: List[str] = Field(description="List of 3-4 improvement areas", min_items=3, max_items=4)

resume_llm=llm.with_structured_output(ResumeAnalysisOutput)

def analyse_resume(resume_content:str,job_role:str):
    system_message = SystemMessage(content=f"""
You are an expert HR professional and resume writer with 15+ years of experience in talent acquisition and career coaching. You specialize in optimizing resumes for both human recruiters and Applicant Tracking Systems (ATS).

Your expertise includes:
- ATS optimization and keyword strategy
- Quantifiable achievement highlighting
- Professional summary crafting
- Industry-specific skill recommendations
- Resume formatting and structure

You provide detailed, actionable feedback that helps candidates significantly improve their job prospects.
""")
        

    human_message = HumanMessage(content=f"""
Analyze this resume for the target job role and provide comprehensive feedback:

TARGET JOB ROLE: {job_role}

RESUME CONTENT:
{resume_content}

Please provide a thorough analysis focusing on:

1. **Overall Quality Assessment**: Rate the resume's professional presentation, content structure, and completeness (1-10 scale)

2. **ATS Compatibility**: Evaluate keyword density, formatting compatibility, and searchability for applicant tracking systems (0-100 scale)

3. **Key Suggestions**: Provide 4-6 specific, actionable recommendations prioritized by impact potential

4. **Professional Summary Rewrite**: Create a compelling 2-3 sentence summary tailored to the target role

5. **Improved Bullet Points**: Transform existing experience into 4-6 quantified achievement statements with metrics when possible

6. **Skills Gap Analysis**: Recommend 5-7 relevant technical/professional skills missing from the current resume

7. **Current Strengths**: Identify 3-4 aspects that are already working well

8. **Improvement Areas**: Highlight 3-4 specific areas needing enhancement

Focus on making this resume highly competitive for the {job_role} position while ensuring ATS compatibility.
""")
    
    messages = [system_message, human_message]
    result = resume_llm.invoke(messages)
    analysis_dict = result.dict()
    analysis_dict["analysis_timestamp"] = datetime.now().isoformat()

    return analysis_dict

