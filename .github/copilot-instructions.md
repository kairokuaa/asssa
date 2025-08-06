<!-- Use this file to provide workspace-specific custom instructions to Copilot. For more details, visit https://code.visualstudio.com/docs/copilot/copilot-customization#_use-a-githubcopilotinstructionsmd-file -->

# N8N Prompt Generator Workspace Instructions

This workspace contains an n8n automation platform setup specifically designed for prompt generation workflows.

## Project Context

- **Platform**: n8n (Node-based automation tool)
- **Environment**: Docker on Windows
- **Purpose**: Creating and managing AI prompt generation workflows
- **Language**: Primarily JSON for workflows, with JavaScript for custom functions

## Key Components

1. **Docker Setup**: Uses docker-compose for easy deployment
2. **Workflow Templates**: Pre-built n8n workflows for prompt generation
3. **Prompt Libraries**: Collections of reusable prompt templates
4. **Integration Support**: Ready for OpenAI, Anthropic, and other AI providers

## Development Guidelines

- Use JSON format for n8n workflow exports
- Follow n8n node naming conventions
- Keep workflows modular and reusable
- Document complex logic with annotations
- Use environment variables for sensitive data (API keys)

## Workflow Structure

- Input nodes for prompt parameters
- Processing nodes for prompt enhancement
- AI service integration nodes
- Output formatting nodes
- Error handling and logging

## Best Practices

- Test workflows in development mode before production
- Use HTTP Request nodes for AI API calls
- Implement proper error handling
- Log important workflow steps
- Use credentials store for API keys
